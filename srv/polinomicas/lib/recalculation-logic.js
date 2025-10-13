import cds from '@sap/cds';

const TOLERANCE = 0.1;

/**
 * Clase que encapsula toda la lógica de negocio para el recálculo de precios.
 * VERSIÓN CORREGIDA: La lógica para índices de VALOR ahora funciona como se espera.
 */
export class RecalculationService {
    constructor(srv) {
        this.entities = srv.entities;
        this.ql = cds.ql;
    }

    /**
     * Proceso completo para recalcular una única posición.
     */
    async processSinglePosition(tx, positionId) {
        const { Historico_Precios } = this.entities;
        const { INSERT } = this.ql;

        const { position, lastHistory } = await this._fetchData(tx, positionId);
        this._validatePosition(position, positionId);

        const previousPrice = lastHistory ? Number(lastHistory.precio) : Number(position.precioBase);
        const previousDate = lastHistory?.fecha || position.contrato?.fechaPrecioBase;

        if (previousPrice == null || !previousDate) {
            throw new cds.error(400, `La posición ${positionId} no tiene un precio o fecha base válidos.`);
        }

        const newPrice = await this._calculateNewPrice(position.polinomica, previousPrice, new Date(previousDate));

        if (Math.abs(newPrice - previousPrice) < 0.01) {
            return {
                status: 'NO_CHANGE',
                message: 'No hay nuevos índices aplicables o la variación es insignificante. El precio no ha cambiado.',
                nuevoPrecio: previousPrice.toFixed(4),
                historicoId: lastHistory?.ID || null
            };
        }

        const newHistoryEntry = this._createNewPriceData(positionId, previousPrice, newPrice);
        await tx.run(INSERT.into(Historico_Precios).entries(newHistoryEntry));
        
        console.log(`Nuevo precio calculado para la posición ${positionId}: ${newHistoryEntry.precio}`);

        return {
            status: 'SUCCESS',
            historicoId: newHistoryEntry.ID,
            nuevoPrecio: newHistoryEntry.precio
        };
    }

    // --- Métodos Privados de Lógica ---
    
    /**
     * Obtiene todos los datos necesarios.
     */
    async _fetchData(tx, positionId) {
        const { Contrato_Posicions, Historico_Precios } = this.entities;
        const { SELECT } = this.ql;
        
        const [position, lastHistory] = await Promise.all([
            tx.run(
                SELECT.one.from(Contrato_Posicions, positionId).columns(p => {
                    p.precioBase,
                    p.contrato(c => c.fechaPrecioBase),
                    p.polinomica(pol => {
                        pol.formula_Polinomicas(fp => {
                            fp.porcentaje_incidencia,
                            fp.indice(i => {
                                i.ID,
                                i.tipoIndice(ti => ti.descripcion),
                                i.indice_Modificacions(im => { im.time, im.porcentaje, im.valor })
                            })
                        })
                    })
                })
            ),
            tx.run(
                SELECT.one.from(Historico_Precios)
                .where({ contrato_Posicion_ID: positionId })
                .orderBy({ ref: ['fecha'], sort: 'desc' })
            )
        ]);
        return { position, lastHistory };
    }

    _validatePosition(position, positionId) {
        // (Sin cambios en esta función)
        if (!position) throw new cds.error(404, `No se encontró la Posición de Contrato con ID ${positionId}`);
        if (!position.polinomica?.formula_Polinomicas?.length) throw new cds.error(400, `La posición ${positionId} no tiene una fórmula polinómica.`);
        const incidenceSum = position.polinomica.formula_Polinomicas.reduce((sum, f) => sum + Number(f.porcentaje_incidencia), 0);
        if (Math.abs(100 - incidenceSum) > TOLERANCE) throw new cds.error(400, `La suma de incidencias para ${positionId} no es 100%.`);
    }
    
    /**
     * Calcula el nuevo precio total sumando los componentes.
     */
    async _calculateNewPrice(polinomica, previousPrice, previousDate) {
        const currentDate = new Date();
        let totalNewPrice = 0;

        for (const formula of polinomica.formula_Polinomicas) {
            const incidence = Number(formula.porcentaje_incidencia) / 100;
            const componentPreviousPrice = previousPrice * incidence;
            const indexType = formula.indice.tipoIndice?.descripcion?.toUpperCase();

            let newComponentPrice = componentPreviousPrice;

            if (indexType === 'PORCENTAJE' || indexType === 'PORCENTUAL') {
                newComponentPrice = this._calculatePercentageComponent(componentPreviousPrice, formula.indice.indice_Modificacions, previousDate, currentDate);
            } else if (indexType === 'VALOR') {
                // Se llama a la función corregida
                newComponentPrice = this._calculateValueComponent(componentPreviousPrice, formula.indice.indice_Modificacions, previousDate, currentDate);
            }

            totalNewPrice += newComponentPrice;
        }

        return totalNewPrice;
    }

    /**
     * Calcula el nuevo precio para un componente basado en porcentajes (IPC).
     */
    _calculatePercentageComponent(componentPrice, modifications, previousDate, currentDate) {
        const applicableIncreases = modifications.filter(mod => {
            const modDate = new Date(mod.time);
            return modDate > previousDate && modDate <= currentDate;
        }).sort((a, b) => new Date(a.time) - new Date(b.time));

        let newPrice = componentPrice;
        for (const increase of applicableIncreases) {
            newPrice *= (1 + (Number(increase.porcentaje) / 100));
        }
        return newPrice;
    }

    /**
     * VERSIÓN CORREGIDA: Calcula el nuevo precio para un componente basado en valores (Dólar).
     */
    _calculateValueComponent(componentPrice, modifications, previousDate, currentDate) {
        if (!modifications || modifications.length === 0) return componentPrice;

        // 1. Filtrar los aumentos que ocurrieron DENTRO del período de ajuste.
        const applicableMods = modifications.filter(mod => {
            const modDate = new Date(mod.time);
            return modDate > previousDate && modDate <= currentDate;
        }).sort((a, b) => new Date(a.time) - new Date(b.time)); // Ordenar por fecha ascendente

        // Si no hay aumentos en el período, no hay cambio.
        if (applicableMods.length === 0) {
            return componentPrice;
        }

        // 2. El valor "viejo" es el PRIMER aumento del período.
        const oldValue = Number(applicableMods[0].valor);

        // 3. El valor "nuevo" es el ÚLTIMO aumento del período.
        const newValue = Number(applicableMods[applicableMods.length - 1].valor);

        // Validar para evitar división por cero o valores no válidos.
        if (oldValue === 0 || isNaN(oldValue) || isNaN(newValue)) {
            return componentPrice;
        }

        // 4. Calcular la proporción y el nuevo precio del componente.
        const variationRatio = newValue / oldValue;
        return componentPrice * variationRatio;
    }

    /**
     * Crea el objeto para el nuevo registro de historial.
     */
    _createNewPriceData(positionId, previousPrice, newPrice) {
        const percentageApplied = previousPrice > 0 ? ((newPrice / previousPrice) - 1) * 100 : 0;
        
        return {
            ID: cds.utils.uuid(),
            precio: newPrice.toFixed(4),
            fecha: new Date().toISOString(),
            porcentajeAplicadoSobreUlitmoRegistro: percentageApplied.toFixed(4),
            contrato_Posicion_ID: positionId
        };
    }
}