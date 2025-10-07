// ESM
import recalcularPosicion from './recalcularPosicion.js'
import recalcularTodo from './recalcularTodo.js'

export default (srv) => {
  recalcularPosicion(srv)
  recalcularTodo(srv)
}
