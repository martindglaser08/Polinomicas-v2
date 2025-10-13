import cds from '@sap/cds';
import axios from 'axios';

// NOTA: Ya no se necesita 'cheerio' para esta función.

export default (srv) => {
    // Obtenemos una referencia a las entidades que vamos a usar
    const { Indices, IndiceModifiaciones } = srv.entities;

    // ... (aquí iría tu código existente para obtenerValorDolarNacion) ...

    /**
     * Acción para obtener el valor del IPC Nacional desde la API de Argenstats.
     * Endpoint para probar: curl -X POST http://localhost:4004/service/polinomicas/obtenerIPC
     */
    srv.on('obtenerIPC', async (req) => {
        try {
            // 1. Obtenemos la URL y la API Key desde la configuración
            const argenstatsConfig = cds.env.requires.IPCApi;
            if (!argenstatsConfig?.credentials?.url || !argenstatsConfig?.credentials?.apiKey) {
                req.error(500, 'La configuración para la destination "ArgenstatsApi" (url y apiKey) no se encontró.');
                return { success: false };
            }
            const apiUrl = argenstatsConfig.credentials.url;
            const apiKey = argenstatsConfig.credentials.apiKey;

            // 2. Usamos Axios para hacer la petición GET con el header de autenticación
            console.log(`Realizando petición a: ${apiUrl}`);
            const response = await axios.get(apiUrl, {
                headers: {
                    'x-api-key': apiKey  // <-- ¡Este es el header clave para la autenticación!
                }
            });
            
            const apiData = response.data;

            // 3. Validamos la respuesta y extraemos el valor del IPC mensual
            if (!apiData.success || !apiData.data?.values?.monthly) {
                req.error(404, 'La respuesta de la API no fue exitosa o no contiene el valor del IPC mensual.');
                return { success: false };
            }

            // Obtenemos el valor numérico y la fecha correspondiente al dato
            const valorMensualIPC = apiData.data.values.monthly;
            const fechaDelDato = apiData.data.date; // Usamos la fecha que provee la API

            // 4. Lógica para interactuar con la Base de Datos
            
            // Buscamos si ya existe un índice para el IPC
            let indiceIPC = await SELECT.one.from(Indices).where({ descripcion: 'IPC Nacional' });
            let logMessage = '';

            // Si no existe, lo creamos
            if (!indiceIPC) {
                console.log('Índice "IPC Nacional" no encontrado. Creando uno nuevo...');
                await INSERT.into(Indices).entries({
                    descripcion: 'IPC Nacional',
                    moneda_code: 'ARS', // O el código que corresponda a un índice porcentual
                    tipoIndice_ID: 2    // Usa un ID de tipo de índice adecuado para el IPC
                });
                indiceIPC = await SELECT.one.from(Indices).where({ descripcion: 'IPC Nacional' });
                logMessage = 'Índice "IPC Nacional" creado exitosamente.';
            } else {
                logMessage = 'Índice "IPC Nacional" encontrado.';
            }

            // Insertamos el nuevo valor en la tabla de modificaciones del índice
            await INSERT.into(IndiceModifiaciones).entries({
                indice_ID: indiceIPC.ID,
                porcentaje: valorMensualIPC,
                time: fechaDelDato // Guardamos el valor con la fecha del período que informa la API
            });

            const finalMessage = `${logMessage} Se insertó el valor ${valorMensualIPC}% con fecha de período ${fechaDelDato}.`;
            console.log(finalMessage);
            
            // Retornamos 'success: true' como define la acción
            return { success: true };

        } catch (error) {
            // Manejo de errores de red o de la API
            const errorMessage = error.response ? JSON.stringify(error.response.data) : error.message;
            console.error('Error en la acción obtenerIPC:', errorMessage);
            req.error(500, `Error al procesar la solicitud: ${errorMessage}`);
            return { success: false };
        }
    });
};