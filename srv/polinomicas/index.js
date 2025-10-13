// ESM
import obtenerValorDolarNacion from './indices/obtenerValorDolarNacion.js'
import obtenerIPC from './indices/obtenerIPC.js'
import recalcularContrato from './recalcularContrato.js'
import recalcularPosicion from './recalcularPosicion.js'
import recalcularTodo from './recalcularTodo.js'

export default (srv) => {
  recalcularPosicion(srv)
  recalcularContrato(srv)
  recalcularTodo(srv)
  obtenerValorDolarNacion(srv) 
  obtenerIPC(srv)
}
