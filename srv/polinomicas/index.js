// ESM
import recalcularContrato from './recalcularContrato.js'
import recalcularPosicion from './recalcularPosicion.js'

export default (srv) => {
  recalcularPosicion(srv)
  recalcularContrato(srv)
}
