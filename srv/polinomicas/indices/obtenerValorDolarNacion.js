import cds from '@sap/cds';
import axios from 'axios';
import * as cheerio from 'cheerio';

// Endpoint para probar: curl -X POST http://localhost:4004/service/polinomicas/obtenerValorDolarNacion
export default (srv) => {
    // Obtenemos una referencia a las entidades que vamos a usar
    // CORRECCIÓN: Usamos 'IndiceModifiaciones' para que coincida con service.cds
    const { Indices, IndiceModifiaciones } = srv.entities;

    srv.on('obtenerValorDolarNacion', async (req) => {
        try {
            // 1. Obtenemos la URL base desde la configuración
            const bnaConfig = cds.env.requires.BnaApi;
            if (!bnaConfig?.credentials?.url) {
                req.error(500, 'La configuración para la destination "BnaApi" no se encontró.');
                return { success: false };
            }
            const baseUrl = bnaConfig.credentials.url;
            const fullUrl = baseUrl + '/Cotizador/MonedasHistorico';

            // 2. Usamos Axios para hacer la petición GET y obtener el HTML
            console.log(`Realizando petición a: ${fullUrl}`);
            const { data: htmlData } = await axios.get(fullUrl);

            // 3. Lógica de Cheerio para parsear el HTML y encontrar el valor
            const $ = cheerio.load(htmlData);
            let valorVenta = null;

            $('table.cotizador tbody tr').each((index, element) => {
                const moneda = $(element).find('td').first().text().trim();
                if (moneda === 'Dolar U.S.A') {
                    const valor = $(element).find('td').eq(2).text().trim();
                    valorVenta = valor;
                    return false; // Detenemos el bucle .each()
                }
            });

            // 4. Si encontramos el valor, procedemos a interactuar con la BD
            if (valorVenta) {
                // Buscamos si ya existe un índice con la descripción "Dolar Nación"
                let indiceDolar = await SELECT.one.from(Indices).where({ descripcion: 'Dolar Nación' });
                let logMessage = '';

                // Si no existe, lo creamos
                if (!indiceDolar) {
                    console.log('Índice "Dolar Nación" no encontrado. Creando uno nuevo...');
                    // El resultado de INSERT en HANA/SQLite no es el registro insertado como en otros CAP runtimes.
                    // Hacemos el insert y luego un select para obtener el registro completo con su ID.
                    await INSERT.into(Indices).entries({
                        descripcion: 'Dolar Nación',
                        moneda_code: 'ARS', // Asignamos la moneda
                        tipoIndice_ID: 1    // Asignamos el tipo de índice
                    });
                    indiceDolar = await SELECT.one.from(Indices).where({ descripcion: 'Dolar Nación' });
                    logMessage = 'Índice "Dolar Nación" creado exitosamente.';
                } else {
                    logMessage = 'Índice "Dolar Nación" encontrado.';
                }

                // Convertimos el valor a número para guardarlo en la BD
                const valorNumerico = parseFloat(valorVenta.replace(',', '.'));

                // Insertamos el nuevo valor en la tabla de modificaciones del índice
                // CORRECCIÓN: Usamos la entidad correcta 'IndiceModifiaciones'
                await INSERT.into(IndiceModifiaciones).entries({
                    indice_ID: indiceDolar.ID,
                    valor: valorNumerico,
                    time: new Date().toISOString() // Usamos la fecha y hora actual
                });

                const finalMessage = `${logMessage} Se insertó el valor $${valorNumerico} con la fecha actual.`;
                console.log(finalMessage);
                
                // Retornamos 'success: true' como define la acción en service.cds
                return { success: true };

            } else {
                req.error(404, 'No se pudo encontrar el valor de venta del dólar en el HTML.');
                return { success: false };
            }

        } catch (error) {
            console.error('Error en la acción obtenerValorDolarNacion:', error.message);
            req.error(500, `Error al procesar la solicitud: ${error.message}`);
            return { success: false };
        }
    });
};

