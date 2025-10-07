// srv/jobs/recalcular-precios.js
import cds from '@sap/cds'
const { SELECT, INSERT } = cds

/**
 * Recorre todas las posiciones y calcula el nuevo precio:
 * - precioAnterior: último histórico o, si no existe, Contrato_Posicion.precioBase
 * - fechaCorte: fecha del último histórico o, si no existe, Contrato.fechaPrecioBase
 */
async function main () {
  const db = await cds.connect()
  const {
    Contrato, Contrato_Posicion, Historico_Precios,
    Formula_Polinomica, Indice, Indice_Modificacion
  } = db.entities('Polinomicas')

  const tx = db.transaction()

  // Traer posiciones con campos necesarios (incluye precioBase)
  const posiciones = await tx.run(
    SELECT.from(Contrato_Posicion)
      .columns('ID', 'descripcion', 'contrato_ID', 'polinomica_ID', 'precioBase')
  )

  let procesadas = 0
  let actualizadas = 0
  let omitidasSinBase = 0          // falta precioBase o fechaPrecioBase
  let omitidasSinCambios = 0
  let omitidasSinPolinomica = 0

  for (const pos of posiciones) {
    procesadas++

    // Contrato y datos base
    const contrato = await tx.run(
      SELECT.one.from(Contrato)
        .columns('ID', 'polinomica_ID', 'fechaPrecioBase')
        .where({ ID: pos.contrato_ID })
    )

    const polinomicaId = pos.polinomica_ID || contrato?.polinomica_ID
    if (!polinomicaId) { omitidasSinPolinomica++; continue }

    // Último histórico (si existe)
    const ultimoHist = await tx.run(
      SELECT.one.from(Historico_Precios)
        .where({ contrato_Posicion_ID: pos.ID })
        .orderBy('fecha desc')
    )

    // fechaCorte: último hist -> fecha; si no, fechaPrecioBase del contrato
    const fechaCorte = ultimoHist?.fecha || contrato?.fechaPrecioBase
    if (!fechaCorte) { omitidasSinBase++; continue }

    // precioAnterior: último hist -> precio; si no, precioBase de la posición
    const precioAnterior = (ultimoHist?.precio != null)
      ? Number(ultimoHist.precio)
      : (pos.precioBase != null ? Number(pos.precioBase) : null)

    if (precioAnterior == null) { omitidasSinBase++; continue }

    // Fórmulas de la polinómica
    const formulas = await tx.run(
      SELECT.from(Formula_Polinomica)
        .columns('ID', 'porcentaje_incidencia', 'indice_ID')
        .where({ polinomica_ID: polinomicaId })
    )
    if (!formulas?.length) { omitidasSinPolinomica++; continue }

    let porcentajeAcumulado = 0 // %
    let valorAcumulado = 0      // moneda

    for (const f of formulas) {
      if (!f.indice_ID || f.porcentaje_incidencia == null) continue

      const ind = await tx.run(
        SELECT.one.from(Indice)
          .columns('ID', 'indicePorValor')
          .where({ ID: f.indice_ID })
      )
      if (!ind) continue

      // Última modificación posterior; si no hay, la última anterior/igual
      let mod = await tx.run(
        SELECT.one.from(Indice_Modificacion)
          .columns('porcentaje', 'valor', 'time')
          .where({ indice_ID: ind.ID, time: { '>': fechaCorte } })
          .orderBy('time desc')
      )
      if (!mod) {
        mod = await tx.run(
          SELECT.one.from(Indice_Modificacion)
            .columns('porcentaje', 'valor', 'time')
            .where({ indice_ID: ind.ID, time: { '<=': fechaCorte } })
            .orderBy('time desc')
        )
      }
      if (!mod) continue

      const incidencia = Number(f.porcentaje_incidencia) || 0
      if (ind.indicePorValor) {
        const deltaValor = Number(mod.valor ?? 0)
        valorAcumulado += deltaValor * (incidencia / 100)
      } else {
        const deltaPct = Number(mod.porcentaje ?? 0)
        porcentajeAcumulado += deltaPct * (incidencia / 100)
      }
    }

    if (Math.abs(porcentajeAcumulado) < 1e-12 && Math.abs(valorAcumulado) < 1e-12) {
      omitidasSinCambios++
      continue
    }

    const nuevoPrecio = +(precioAnterior * (1 + porcentajeAcumulado / 100) + valorAcumulado).toFixed(4)

    await tx.run(
      INSERT.into(Historico_Precios).entries({
        ID: cds.utils.uuid(),
        precio: nuevoPrecio,
        fecha: new Date(),
        porcentajeAplicadoSobreUlitmoRegistro: porcentajeAcumulado,
        contrato_Posicion_ID: pos.ID
      })
    )

    actualizadas++
  }

  await tx.commit()

  console.log(JSON.stringify({
    procesadas, actualizadas,
    omitidasSinBase, omitidasSinCambios, omitidasSinPolinomica
  }, null, 2))
}

main().catch(e => {
  console.error(e)
  process.exit(1)
})
