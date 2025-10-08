import cds from '@sap/cds';

export default (srv) => {
    // --- Entidades y QL del servicio ---
    // Se definen aquí para que todas las funciones internas tengan acceso.
    const { Contrato_Posicions, Historico_Precios } = srv.entities;
    const { SELECT, INSERT } = cds.ql;

    // --- Constantes de Configuración ---
    const TOLERANCE = 0.1; // Tolerancia para la validación de la suma de incidencias (99.9% a 100.1%)

    /**
     * Filtra los aumentos de un índice que son aplicables entre la fecha del último histórico y la fecha actual.
     * @param {object} formula - La fórmula que contiene el índice y sus modificaciones.
     * @param {Date} lastModificationDate - La fecha del último precio registrado.
     * @param {Date} currentDate - La fecha actual.
     * @returns {Array} - Un array con las modificaciones de índice aplicables.
     */
    const getApplicableIncreases = (formula, lastModificationDate, currentDate) => {
        if (!formula.indice?.indice_Modificacions) {
            return [];
        }
        return formula.indice.indice_Modificacions.filter(increase => {
            const increaseDate = new Date(increase.time);
            return increaseDate >= lastModificationDate && increaseDate <= currentDate;
        });
    };

    /**
     * Calcula el factor de variación total basado en una fórmula polinómica y el último registro histórico.
     * @param {object} polinomica - El objeto de la polinómica con sus fórmulas e índices.
     * @param {object|null} lastHistory - El último registro del histórico de precios.
     * @returns {number} - El factor de variación total (ej: 1.05 para un 5% de aumento).
     */
    const calculateTotalVariationFactor = (polinomica, lastHistory) => {
        if (!lastHistory) {
            return 1;
        }

        const lastModificationDate = new Date(lastHistory.fecha);
        const currentDate = new Date();

        if (lastModificationDate.toDateString() === currentDate.toDateString() || lastModificationDate > currentDate) {
            return 1;
        }

        const totalPercentageIncrease = polinomica.formula_Polinomicas.reduce((totalIncrease, formula) => {
            const applicableIncreases = getApplicableIncreases(formula, lastModificationDate, currentDate);
            
            const increaseForFormula = applicableIncreases.reduce((sum, increase) => {
                const incidence = formula.porcentaje_incidencia / 100;
                return sum + (increase.porcentaje * incidence);
            }, 0);

            return totalIncrease + increaseForFormula;
        }, 0);
        
        return 1 + totalPercentageIncrease / 100;
    };


    /**
     * Obtiene los datos necesarios (posición y último histórico) de la base de datos.
     * @param {object} tx - La transacción de CDS.
     * @param {string} positionId - El ID de la posición del contrato.
     * @returns {Promise<object>} - Un objeto con la `position` y `lastHistory`.
     */
    const fetchData = async (tx, positionId) => {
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
                                i.descripcion,
                                i.indice_Modificacions(im => {
                                    im.valor,
                                    im.time,
                                    im.porcentaje
                                })
                            })
                        })
                    })
                })
            ),
            tx.run(
                SELECT.one.from(Historico_Precios)
                .where({
                    contrato_Posicion_ID: positionId,
                    fecha: { '<=': new Date().toISOString() }
                })
                .orderBy({ ref: ['fecha'], sort: 'desc' })
            )
        ]);

        return { position, lastHistory };
    };

    /**
     * Valida que los datos de la posición sean correctos para el cálculo.
     * @param {object} position - El objeto de la posición del contrato.
     * @param {string} positionId - El ID de la posición para los mensajes de error.
     * @throws {Error} - Lanza un error si la validación falla.
     */
    const validatePosition = (position, positionId) => {
        if (!position) {
            throw new cds.error(404, `No se encontró la Posición de Contrato con ID ${positionId}`);
        }
        if (!position.polinomica?.formula_Polinomicas?.length) {
            throw new cds.error(400, 'La posición no tiene una fórmula polinómica asignada o la fórmula está vacía.');
        }

        const incidenceSum = position.polinomica.formula_Polinomicas.reduce((sum, f) => sum + Number(f.porcentaje_incidencia), 0);
        if (Math.abs(100 - incidenceSum) > TOLERANCE) {
            throw new cds.error(400, `La suma de los porcentajes de incidencia (${incidenceSum}%) en la fórmula polinómica no es 100%.`);
        }
    };

    /**
     * Prepara los datos para el nuevo registro en el histórico.
     * @param {string} positionId - El ID de la posición.
     * @param {number} previousPrice - El precio anterior sobre el cual se calcula el nuevo precio.
     * @param {number} variationFactor - El factor de variación (ej: 1.05).
     * @returns {object} - El objeto listo para ser insertado en la base de datos.
     */
    const createNewPriceData = (positionId, previousPrice, variationFactor) => {
        const newPrice = (previousPrice * variationFactor);
        const percentageApplied = (variationFactor - 1) * 100;

        return {
            ID: cds.utils.uuid(),
            precio: newPrice.toFixed(4),
            fecha: new Date().toISOString(),
            porcentajeAplicadoSobreUlitmoRegistro: percentageApplied.toFixed(4),
            contrato_Posicion_ID: positionId
        };
    };

    /**
     * Acción principal para recalcular el precio de una posición de contrato.
     */
    srv.on('recalcularPosicion', async (req) => {
        const { posicionId } = req.data;
        if (!posicionId) {
            return req.reject(400, 'Parámetro requerido [posicionId] no fue proporcionado.');
        }

        const tx = cds.tx(req);

        // 1. Obtener los datos.
        const { position, lastHistory } = await fetchData(tx, posicionId);

        // 2. Validar los datos.
        validatePosition(position, posicionId);

        // 3. Determinar el precio y la fecha de referencia.
        const previousPrice = lastHistory ? Number(lastHistory.precio) : Number(position.precioBase);
        const previousDate = lastHistory?.fecha || position.contrato?.fechaPrecioBase;

        if (previousPrice == null || previousDate == null) {
            return req.reject(400, 'La posición no tiene un precio o fecha base para iniciar el cálculo.');
        }
        
        // 4. Calcular la variación.
        const variationFactor = calculateTotalVariationFactor(position.polinomica, lastHistory);

        if (variationFactor === 1) {
            return {
                success: true,
                message: 'No hay nuevos índices para aplicar. El precio no ha cambiado.',
                nuevoPrecio: previousPrice.toFixed(4),
                historicoId: lastHistory?.ID || null
            };
        }

        // 5. Crear y guardar el nuevo registro histórico.
        const newHistoryEntry = createNewPriceData(posicionId, previousPrice, variationFactor);
        
        await tx.run(INSERT.into(Historico_Precios).entries(newHistoryEntry));
        
        console.log(`Nuevo precio calculado para la posición ${posicionId}: ${newHistoryEntry.precio}`);

        // 6. Devolver una respuesta exitosa.
        return {
            success: true,
            historicoId: newHistoryEntry.ID,
            nuevoPrecio: newHistoryEntry.precio
        };
    });
};