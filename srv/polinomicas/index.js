// ESM
import obtenerValorDolarNacion from './obtenerValorDolarNacion.js'
import recalcularContrato from './recalcularContrato.js'
import recalcularPosicion from './recalcularPosicion.js'
import recalcularTodo from './recalcularTodo.js'

export default (srv) => {
  recalcularPosicion(srv)
  recalcularContrato(srv)
  recalcularTodo(srv)
  obtenerValorDolarNacion(srv) 
}
