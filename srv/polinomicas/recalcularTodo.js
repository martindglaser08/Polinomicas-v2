import cds from '@sap/cds';
import { RecalculationService } from './lib/recalculation-logic.js';

export default (srv) => {
    const { Contrato_Posicions } = srv.entities;
    const { SELECT } = cds.ql;

    // 1. Reutilizamos la misma clase de lógica
    const recalculation = new RecalculationService(srv);

    /**
     * Acción para recalcular el precio de TODAS las posiciones existentes.
     * Ideal para ser ejecutada por un job programado.
     */
    srv.on('recalcularTodo', async (req) => {
        const tx = cds.tx(req);

        // 2. La única diferencia: obtenemos TODAS las posiciones, sin filtro.
        console.log('Iniciando job de recálculo masivo total...');
        const allPositions = await tx.run(
            SELECT.from(Contrato_Posicions, ['ID'])
        );

        if (!allPositions || allPositions.length === 0) {
            console.log('No se encontraron posiciones para recalcular.');
            return { message: 'No se encontraron posiciones para recalcular.' };
        }
        
        console.log(`Se encontraron ${allPositions.length} posiciones para procesar.`);

        // 3. El resto del código es idéntico: iterar y procesar.
        const results = [];
        for (const pos of allPositions) {
            try {
                // Se llama a la misma función reutilizable
                const result = await recalculation.processSinglePosition(tx, pos.ID);
                results.push({ posicionId: pos.ID, ...result });
            } catch (error) {
                console.error(`Error CRÍTICO procesando posición ${pos.ID} durante el job masivo:`, error.message);
                results.push({ posicionId: pos.ID, status: 'ERROR', message: error.message });
            }
        }
        
        const summary = {
            total: results.length,
            success: results.filter(r => r.status === 'SUCCESS').length,
            noChange: results.filter(r => r.status === 'NO_CHANGE').length,
            errors: results.filter(r => r.status === 'ERROR').length,
        };
        
        console.log('Job de recálculo masivo finalizado.', summary);
        
        // 4. Devolvemos un resumen completo de la operación.
        return {
            message: 'Proceso de recálculo total completado.',
            summary: summary,
            details: results
        };
    });
};