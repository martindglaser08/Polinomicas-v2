import cds from '@sap/cds';
import axios from 'axios';

export default (srv) => {
    // Obtenemos una referencia a las entidades que vamos a usar
    const { Indices, IndiceModifiaciones } = srv.entities;

    /**
     * Acción para obtener el valor del IPC Nacional desde la API de Argenstats.
     * Si ya existe un valor para el mismo día, no se realiza ninguna acción.
     * Si no existe, se inserta el nuevo valor.
     * Endpoint para probar: curl -X POST http://localhost:4004/service/polinomicas/obtenerIPC
     */
    srv.on('obtenerIPC', async (req) => {
        try {
            // 1. Obtenemos la URL y la API Key desde la configuración
            const argenstatsConfig = cds.env.requires.IPCApi;
            if (!argenstatsConfig?.credentials?.url || !argenstatsConfig?.credentials?.apiKey) {
                req.error(500, 'La configuración para la destination "IPCApi" no se encontró.');
                return { success: false };
            }
            const apiUrl = argenstatsConfig.credentials.url;
            const apiKey = argenstatsConfig.credentials.apiKey;

            // 2. Usamos Axios para hacer la petición GET
            console.log(`Realizando petición a: ${apiUrl}`);
            const response = await axios.get(apiUrl, {
                headers: {
                    'x-api-key': apiKey
                }
            });
            
            const apiData = response.data;

            // 3. Validamos la respuesta y extraemos el valor del IPC mensual
            if (!apiData.success || typeof apiData.data?.values?.monthly === 'undefined') {
                req.error(404, 'La respuesta de la API no fue exitosa o no contiene el valor del IPC mensual.');
                return { success: false };
            }

            const valorMensualIPC = apiData.data.values.monthly;
            const fechaDelDato = apiData.data.date;

            // 4. Buscamos o creamos el índice "IPC Nacional"
            let indiceIPC = await SELECT.one.from(Indices).where({ descripcion: 'IPC Nacional' });

            if (!indiceIPC) {
                console.log('Índice "IPC Nacional" no encontrado. Creando uno nuevo...');
                await INSERT.into(Indices).entries({
                    descripcion: 'IPC Nacional',
                    moneda_code: 'ARS',
                    tipoIndice_ID: 2
                });
                indiceIPC = await SELECT.one.from(Indices).where({ descripcion: 'IPC Nacional' });
            }

            // 5. NUEVA LÓGICA: Verificar si ya existe un registro para esa fecha antes de insertar
            
            // Para una búsqueda robusta, definimos el inicio y fin del día
            const fechaInicioDia = new Date(fechaDelDato);
            fechaInicioDia.setUTCHours(0, 0, 0, 0);

            const fechaFinDia = new Date(fechaDelDato);
            fechaFinDia.setUTCHours(23, 59, 59, 999);

            // Buscamos si ya existe una modificación para este índice en el rango de ese día
            const modificacionExistente = await SELECT.one.from(IndiceModifiaciones).where({
                indice_ID: indiceIPC.ID,
                time: {
                    '>=': fechaInicioDia.toISOString(),
                    '<=': fechaFinDia.toISOString()
                }
            });
            
            // 6. ACTUAR SOLO SI NO EXISTE UN REGISTRO PREVIO
            if (modificacionExistente) {
                // Si ya existe, no hacemos nada y solo informamos en la consola.
                const message = `✅ Ya existe un valor para el índice "IPC Nacional" en la fecha ${fechaDelDato}. No se realizó ninguna acción.`;
                console.log(message);
            } else {
                // Si no existe, procedemos con la inserción.
                await INSERT.into(IndiceModifiaciones).entries({
                    indice_ID: indiceIPC.ID,
                    porcentaje: valorMensualIPC,
                    time: fechaDelDato
                });
                const message = `✔️ Se insertó un nuevo valor de ${valorMensualIPC}% para el índice "IPC Nacional" en la fecha ${fechaDelDato}.`;
                console.log(message);
            }
            
            // La operación es exitosa en ambos casos (no insertar no es un error)
            return { success: true };

        } catch (error) {
            const errorMessage = error.response ? JSON.stringify(error.response.data) : error.message;
            console.error('❌ Error en la acción obtenerIPC:', errorMessage);
            req.error(500, `Error al procesar la solicitud: ${errorMessage}`);
            return { success: false };
        }
    });
};