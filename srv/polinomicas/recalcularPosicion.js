import cds from '@sap/cds';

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
    // Se obtienen todos los datos necesarios con el mínimo de consultas.
    const [posicion, ultimoHist] = await Promise.all([
      // Consulta 1: Obtiene la posición, su contrato, su polinómica, fórmulas,
      // índices y todas las modificaciones de cada índice en una sola llamada.
      tx.run(
        SELECT.one.from(Contrato_Posicions, posicionId).columns(p => {
          p.precioBase,
          p.contrato(c => c.fechaPrecioBase), // Necesario si no hay histórico
          p.polinomica(pol => {
            pol.formula_Polinomicas(fp => {
              fp.porcentaje_incidencia,
              // CORRECCIÓN: Se utiliza el builder de forma explícita para seleccionar columnas de 'indice'
              // y luego pasar un objeto de configuración para la expansión de la composición anidada.
              fp.indice(i => {
                i('*'); // 1. Se seleccionan todas las columnas de la entidad Indice.
                i.indice_Modificacions({ // 2. Se pasa un objeto para configurar la expansión.
                    columns: im => {
                        im.valor,
                        im.time
                    },
                    orderBy: [{ ref: ['time'], sort: 'desc' }]
                });
              })
            })
          })
        })
      ),
      // Consulta 2: Obtiene el último registro de precio histórico para la posición.
      tx.run(
        SELECT.one.from(Historico_Precios)
          .where({ contrato_Posicion_ID: posicionId })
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

    console.log(`posicion: ${JSON.stringify(posicion)}`)

    console.log(`ultimo historico: ${JSON.stringify(ultimoHist)}`)

    // --- LÓGICA DE NEGOCIO ---

    // 1. Determinar el precio y la fecha de referencia para el cálculo.
    // Se usa el último histórico si existe; si no, se usa el precio base del contrato.
    const fechaAnterior = ultimoHist?.fecha || posicion.contrato?.fechaPrecioBase;
    const precioAnterior = ultimoHist ? Number(ultimoHist.precio) : Number(posicion.precioBase);

    if (precioAnterior == null || fechaAnterior == null) {
      return req.reject(400, 'La posición no tiene un precio base o fecha base para iniciar el cálculo.');
    }

    // 2. Calcular la variación porcentual total sumando el impacto de cada índice en la fórmula.
    let variacionPorcentualTotal = 0;
    for (const formula of posicion.polinomica.formula_Polinomicas) {
      const modificaciones = formula.indice?.indice_Modificacions;
      if (!modificaciones?.length) continue; // Si un índice no tiene modificaciones, se omite.

      const valorReciente = modificaciones[0].valor; // El más reciente por el 'orderBy'

      // Encontrar el valor del índice en la fecha del último precio o anterior.
      const modAnterior = modificaciones.find(m => new Date(m.time) <= new Date(fechaAnterior));
      const valorAnterior = modAnterior?.valor;

      // Calcular la variación del índice y su impacto en el precio total.
      if (valorReciente != null && valorAnterior != null && valorAnterior !== 0) {
        const variacionIndice = (Number(valorReciente) - Number(valorAnterior)) / Number(valorAnterior);
        const impactoEnPrecio = variacionIndice * (Number(formula.porcentaje_incidencia) / 100);
        variacionPorcentualTotal += impactoEnPrecio;
      }
    }

    // 3. Calcular el nuevo precio e insertar el registro en el histórico.
    const porcentajeAplicado = variacionPorcentualTotal * 100;
    const nuevoPrecio = +(precioAnterior * (1 + variacionPorcentualTotal)).toFixed(4);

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