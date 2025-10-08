import cds from '@sap/cds';

/**
 * Calcula la variación porcentual total basada en la fórmula polinómica y la fecha de referencia.
  * @param {object} polinomica - El objeto de la polinómica con sus fórmulas e índices expandidos.
   * @returns {number} - La variación porcentual total (ej: 0.05 para un 5%).
    */
function _calcularVariacionTotal(polinomica, ultimoHist) {
  if(!ultimoHist){
    return 0
  }

  let variacionPorcentualTotal = 0;
  let porcentaje_incidencia
  let porcentajeAumento = 0;
  const fechaActual = new Date();
  const fechaUltimaModificacion = new Date(ultimoHist.fecha);
  if(fechaUltimaModificacion >= fechaActual){
    return 0
  }

  for (const formula of polinomica.formula_Polinomicas) {
    //ejemplo IPC
    porcentaje_incidencia = formula.porcentaje_incidencia / 100;
    const AumentosAAplicar = formula.indice.indice_Modificacions.filter((aumento) => new Date(aumento.time) <= fechaActual && new Date(aumento.time) >= fechaUltimaModificacion)
    
    for(const aumento of AumentosAAplicar){
      porcentajeAumento += aumento.porcentaje * porcentaje_incidencia
    }

    console.log(JSON.stringify(AumentosAAplicar))
  }
  variacionPorcentualTotal = 1 + porcentajeAumento / 100
  return variacionPorcentualTotal;
}


export default (srv) => {
  // Se definen las entidades que se van a utilizar en el servicio
  const { Contrato_Posicions, Historico_Precios } = srv.entities;
  const { SELECT, INSERT } = cds.ql;

  /**
     * Acción para recalcular el precio de una posición de contrato basado en su fórmula polinómica.
        */
  srv.on('recalcularPosicion', async (req) => {
    const { posicionId } = req.data;
    if (!posicionId) {
      return req.reject(400, 'Parámetro requerido [posicionId] no fue proporcionado.');
    }

    const tx = cds.tx(req);

    // --- OPTIMIZACIÓN: Ejecutar consultas en paralelo ---
    const [posicion, ultimoHist] = await Promise.all([
      // Consulta 1: Obtiene la posición y todos sus datos anidados necesarios.
      tx.run(
        SELECT.one.from(Contrato_Posicions, posicionId).columns(p => {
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
      // Consulta 2: Obtiene el último registro de precio histórico.
      tx.run(
        SELECT.one.from(Historico_Precios)
          .where({
            contrato_Posicion_ID: posicionId,
            fecha: { '<=': new Date().toISOString() }
          })
          .orderBy({ ref: ['fecha'], sort: 'desc' })
      )
    ]);

    // --- VALIDACIONES ---
    if (!posicion) {
      return req.reject(404, `No se encontró la Posición de Contrato con ID ${posicionId}`);
    }
    if (!posicion.polinomica?.formula_Polinomicas?.length) {
      return req.reject(400, 'La posición no tiene una fórmula polinómica asignada o la fórmula está vacía.');
    }

    // Validación para asegurar que la suma de incidencias sea 100%.
    const sumaIncidencias = posicion.polinomica.formula_Polinomicas.reduce((sum, f) => sum + Number(f.porcentaje_incidencia), 0);
    // Se usa una pequeña tolerancia para evitar problemas con puntos flotantes.
    if (sumaIncidencias < 99.9 || sumaIncidencias > 100.1) {
      return req.reject(400, `La suma de los porcentajes de incidencia (${sumaIncidencias}%) en la fórmula polinómica no es 100%.`);
    }

    // --- LÓGICA DE NEGOCIO ---

    // 1. Determinar el precio y la fecha de referencia.
    const fechaAnterior = ultimoHist?.fecha || posicion.contrato?.fechaPrecioBase;
    const precioAnterior = ultimoHist ? Number(ultimoHist.precio) : Number(posicion.precioBase);

    if (precioAnterior == null || fechaAnterior == null) {
      return req.reject(400, 'La posición no tiene un precio base o fecha base para iniciar el cálculo.');
    }

    // 2. Calcular la variación porcentual total llamando a la función modularizada.
    const variacionPorcentualTotal = _calcularVariacionTotal(posicion.polinomica, ultimoHist);

    // 3. Calcular el nuevo precio e insertar el registro en el histórico.
    const nuevoPrecio = (precioAnterior * variacionPorcentualTotal).toFixed(4);
    const porcentajeAplicado = (variacionPorcentualTotal - 1) * 100;
    const historicoEntry = {
      ID: cds.utils.uuid(),
      precio: nuevoPrecio,
      fecha: new Date(),
      porcentajeAplicadoSobreUlitmoRegistro: porcentajeAplicado.toFixed(4),
      contrato_Posicion_ID: posicionId
    };

    await tx.run(INSERT.into(Historico_Precios).entries(historicoEntry));

    console.log(`Nuevo precio calculado para la posición ${posicionId}: ${nuevoPrecio}`);

    // Se devuelve un resultado exitoso con información útil.
    return {
      success: true,
      historicoId: historicoEntry.ID,
      nuevoPrecio: historicoEntry.precio
    };
  });
}
