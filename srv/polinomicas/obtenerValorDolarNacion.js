import cds from '@sap/cds';
import axios from 'axios'; // Lo volvemos a necesitar
import * as cheerio from 'cheerio';
// curl -X POST http://localhost:4004/service/polinomicas/obtenerValorDolarNacion
export default (srv) => {
    srv.on('obtenerValorDolarNacion', async (req) => {
        try {
            // 1. Obtenemos la URL base desde la configuración que CAP ya leyó
            const bnaConfig = cds.env.requires.BnaApi;
            const baseUrl = bnaConfig.credentials.url;
            const fullUrl = baseUrl + '/Cotizador/MonedasHistorico';

            // 2. Usamos Axios para hacer la petición GET a la URL obtenida
            console.log(`Realizando petición a: ${fullUrl}`);
            const { data: htmlData } = await axios.get(fullUrl);

            // 3. Tu lógica de Cheerio para parsear el HTML (sin cambios)
            const $ = cheerio.load(htmlData);
            let valorVenta = null;

            $('table.cotizador tbody tr').each((index, element) => {
                const moneda = $(element).find('td').first().text().trim();
                if (moneda === 'Dolar U.S.A') {
                    const valor = $(element).find('td').eq(2).text().trim();
                    valorVenta = valor;
                    return false;
                }
            });

            // 4. Retornamos el resultado
            if (valorVenta) {
                return `El valor de venta del dólar es: $${valorVenta}`;
            } else {
                return 'No se pudo encontrar el valor de venta del dólar en el HTML.';
            }

        } catch (error) {
            console.error('Error en la acción obtenerValorDolarNacion:', error.message);
            req.error(500, `Error al procesar la solicitud: ${error.message}`);
        }
    });
};
