import cds from '@sap/cds';
import { RecalculationService } from './lib/recalculation-logic.js';

export default (srv) => {
    const { Contrato_Posicions } = srv.entities;
    const { SELECT } = cds.ql;

    // Instancia el servicio de lógica
    const recalculation = new RecalculationService(srv);

    /**
     * Acción para recalcular el precio de TODAS las posiciones de un contrato.
     */
    srv.on('recalcularContrato', async (req) => {
        const { contratoId } = req.data;
        if (!contratoId) {
            return req.reject(400, 'Parámetro requerido [contratoId] no fue proporcionado.');
        }

        const tx = cds.tx(req);

        // 1. Obtener todas las posiciones del contrato
        const positions = await tx.run(
            SELECT.from(Contrato_Posicions, ['ID']).where({ contrato_ID: contratoId })
        );

        if (!positions || positions.length === 0) {
            return { message: `No se encontraron posiciones para el contrato ${contratoId}.` };
        }

        // 2. Procesar cada posición en un bucle
        const results = [];
        for (const pos of positions) {
            try {
                const result = await recalculation.processSinglePosition(tx, pos.ID);
                results.push({ posicionId: pos.ID, ...result });
            } catch (error) {
                console.error(`Error procesando posición ${pos.ID} del contrato ${contratoId}:`, error.message);
                results.push({ posicionId: pos.ID, status: 'ERROR', message: error.message });
            }
        }
        
        // 3. Devolver un resumen de la operación
        return {
            message: `Proceso completado para el contrato ${contratoId}.`,
            summary: {
                total: results.length,
                success: results.filter(r => r.status === 'SUCCESS').length,
                noChange: results.filter(r => r.status === 'NO_CHANGE').length,
                errors: results.filter(r => r.status === 'ERROR').length,
            },
            details: results
        };
    });
};