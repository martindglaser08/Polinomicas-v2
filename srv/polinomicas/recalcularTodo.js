// srv/polinomicas/recalcularTodo.js
import cds from '@sap/cds'
const { SELECT, INSERT } = cds

export default (srv) => {
  const {
    Contrato,
    Contrato_Posicion,
    Historico_Precios,
    Formula_Polinomica,
    Indice,
    Indice_Modificacion
  } = srv.entities

  const calcularNuevoPrecio = async (tx, posicionId) => {
    // Posición con precioBase
    const pos = await tx.run(
      SELECT.one.from(Contrato_Posicion)
        .columns('ID', 'contrato_ID', 'polinomica_ID', 'precioBase')
        .where({ ID: posicionId })
    )
    if (!pos) return { skip: true, reason: 'POS_NO_ENCONTRADA' }

    const contrato = await tx.run(
      SELECT.one.from(Contrato)
        .columns('ID', 'polinomica_ID', 'fechaPrecioBase')
        .where({ ID: pos.contrato_ID })
    )

    const polinomicaId = pos.polinomica_ID || contrato?.polinomica_ID
    if (!polinomicaId) return { skip: true, reason: 'SIN_POLINOMICA' }

    const ultimoHist = await tx.run(
      SELECT.one.from(Historico_Precios)
        .where({ contrato_Posicion_ID: pos.ID })
        .orderBy('fecha desc')
    )

    const fechaCorte = ultimoHist?.fecha || contrato?.fechaPrecioBase
    if (!fechaCorte) return { skip: true, reason: 'SIN_FECHA_BASE' }

    const precioAnterior = (ultimoHist?.precio != null)
      ? Number(ultimoHist.precio)
      : (pos.precioBase != null ? Number(pos.precioBase) : null)

    if (precioAnterior == null) return { skip: true, reason: 'SIN_PRECIO_BASE' }

    const formulas = await tx.run(
      SELECT.from(Formula_Polinomica).where({ polinomica_ID: polinomicaId })
    )
    if (!formulas?.length) return { skip: true, reason: 'SIN_FORMULAS' }

    let porcentajeAcumulado = 0
    let valorAcumulado = 0

    for (const f of formulas) {
      if (!f.indice_ID || f.porcentaje_incidencia == null) continue

      const ind = await tx.run(
        SELECT.one.from(Indice).where({ ID: f.indice_ID })
      )
      if (!ind) continue

      // Última modificación posterior; si no hay, la última anterior/igual
      let mod = await tx.run(
        SELECT.one.from(Indice_Modificacion)
          .where({ indice_ID: ind.ID, time: { '>': fechaCorte } })
          .orderBy('time desc')
      )
      if (!mod) {
        mod = await tx.run(
          SELECT.one.from(Indice_Modificacion)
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
      return { skip: true, reason: 'SIN_CAMBIOS' }
    }

    const nuevoPrecio = +(precioAnterior * (1 + porcentajeAcumulado / 100) + valorAcumulado).toFixed(4)
    const historicoId = cds.utils.uuid()

    await tx.run(
      INSERT.into(Historico_Precios).entries({
        ID: historicoId,
        precio: nuevoPrecio,
        fecha: new Date(),
        porcentajeAplicadoSobreUlitmoRegistro: porcentajeAcumulado,
        contrato_Posicion_ID: pos.ID
      })
    )

    return { historicoId, nuevoPrecio }
  }

  srv.on('recalcularTodo', async (req) => {
    const tx = cds.tx(req)
    const posiciones = await tx.run(
      SELECT.from(Contrato_Posicion).columns('ID')
    )

    let total = 0, actualizadas = 0, omitidas = 0
    for (const p of posiciones) {
      total++
      const res = await calcularNuevoPrecio(tx, p.ID)
      if (res?.skip) omitidas++
      else actualizadas++
    }
    return { total, actualizadas, omitidas }
  })
}
