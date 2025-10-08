import cds from '@sap/cds';
import { RecalculationService } from './lib/recalculation-logic.js';

export default (srv) => {
    // Instancia el servicio de lógica una vez por cada contexto de servicio
    const recalculation = new RecalculationService(srv);

    /**
     * Acción para recalcular el precio de UNA posición de contrato.
     */
    srv.on('recalcularPosicion', async (req) => {
        const { posicionId } = req.data;
        if (!posicionId) {
            return req.reject(400, 'Parámetro requerido [posicionId] no fue proporcionado.');
        }

        const tx = cds.tx(req);
        try {
            const result = await recalculation.processSinglePosition(tx, posicionId);
            return { success: true, ...result };
        } catch (error) {
            console.error(`Error en 'recalcularPosicion' para ID ${posicionId}:`, error);
            // Propaga el error para que el framework lo maneje
            req.reject(error.code || 500, error.message);
        }
    });
};