import cds from '@sap/cds'
import initPolinomicas from './polinomicas/index.js'

export default cds.service.impl(function () {
  initPolinomicas(this) // "this" = instancia del servicio
})
