import cds from '@sap/cds';

const TOLERANCE = 0.1;

/**
 * Clase que encapsula toda la lógica de negocio para el recálculo de precios.
 * Se instancia con el contexto del servicio (srv) para tener acceso a entidades y QL.
 */
export class RecalculationService {
    constructor(srv) {
        this.entities = srv.entities;
        this.ql = cds.ql;
    }

    /**
     * Proceso completo para recalcular una única posición.
     * Orquesta todos los pasos: obtener datos, validar, calcular y guardar.
     * @param {object} tx - La transacción de CDS activa.
     * @param {string} positionId - El ID de la posición a procesar.
     * @returns {Promise<object>} - El resultado de la operación.
     */
    async processSinglePosition(tx, positionId) {
        const { Contrato_Posicions, Historico_Precios } = this.entities;
        const { INSERT } = this.ql;

        // 1. Obtener los datos.
        const { position, lastHistory } = await this._fetchData(tx, positionId);

        // 2. Validar los datos.
        this._validatePosition(position, positionId);

        // 3. Determinar el precio y la fecha de referencia.
        const previousPrice = lastHistory ? Number(lastHistory.precio) : Number(position.precioBase);
        const previousDate = lastHistory?.fecha || position.contrato?.fechaPrecioBase;

        if (previousPrice == null || previousDate == null) {
            throw new cds.error(400, `La posición ${positionId} no tiene un precio o fecha base.`);
        }

        // 4. Calcular la variación.
        const variationFactor = this._calculateTotalVariationFactor(position.polinomica, lastHistory);

        if (variationFactor === 1) {
            return {
                status: 'NO_CHANGE',
                message: 'No hay nuevos índices para aplicar. El precio no ha cambiado.',
                nuevoPrecio: previousPrice.toFixed(4),
                historicoId: lastHistory?.ID || null
            };
        }

        // 5. Crear y guardar el nuevo registro histórico.
        const newHistoryEntry = this._createNewPriceData(positionId, previousPrice, variationFactor);
        await tx.run(INSERT.into(Historico_Precios).entries(newHistoryEntry));
        
        console.log(`Nuevo precio calculado para la posición ${positionId}: ${newHistoryEntry.precio}`);

        return {
            status: 'SUCCESS',
            historicoId: newHistoryEntry.ID,
            nuevoPrecio: newHistoryEntry.precio
        };
    }

    // --- Métodos Privados de Lógica ---
    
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
                                i.indice_Modificacions(im => { im.time, im.porcentaje })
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
        if (!position) {
            throw new cds.error(404, `No se encontró la Posición de Contrato con ID ${positionId}`);
        }
        if (!position.polinomica?.formula_Polinomicas?.length) {
            throw new cds.error(400, `La posición ${positionId} no tiene una fórmula polinómica.`);
        }
        const incidenceSum = position.polinomica.formula_Polinomicas.reduce((sum, f) => sum + Number(f.porcentaje_incidencia), 0);
        if (Math.abs(100 - incidenceSum) > TOLERANCE) {
            throw new cds.error(400, `La suma de incidencias para ${positionId} no es 100%.`);
        }
    }

    _calculateTotalVariationFactor(polinomica, lastHistory) {
        if (!lastHistory) return 1;
        const lastModificationDate = new Date(lastHistory.fecha);
        const currentDate = new Date();
        if (lastModificationDate >= currentDate) return 1;

        const totalPercentageIncrease = polinomica.formula_Polinomicas.reduce((total, formula) => {
            const applicableIncreases = this._getApplicableIncreases(formula, lastModificationDate, currentDate);
            const increaseForFormula = applicableIncreases.reduce((sum, increase) => {
                return sum + (increase.porcentaje * (formula.porcentaje_incidencia / 100));
            }, 0);
            return total + increaseForFormula;
        }, 0);
        
        return 1 + totalPercentageIncrease / 100;
    }

    _getApplicableIncreases(formula, lastModificationDate, currentDate) {
        if (!formula.indice?.indice_Modificacions) return [];
        return formula.indice.indice_Modificacions.filter(increase => {
            const increaseDate = new Date(increase.time);
            return increaseDate > lastModificationDate && increaseDate <= currentDate;
        });
    }

    _createNewPriceData(positionId, previousPrice, variationFactor) {
        const newPrice = (previousPrice * variationFactor);
        const percentageApplied = (variationFactor - 1) * 100;
        return {
            ID: cds.utils.uuid(),
            precio: newPrice.toFixed(4),
            fecha: new Date().toISOString(),
            porcentajeAplicadoSobreUlitmoRegistro: percentageApplied.toFixed(4),
            contrato_Posicion_ID: positionId
        };
    }
}