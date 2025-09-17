using { Polinomicas as my } from '../db/schema.cds';

@path: '/service/polinomicas'
@requires: 'authenticated-user'
service polinomicasSrv {
  @odata.draft.enabled
  entity Contratos as projection on my.Contrato;
  entity Contrato_Posicions as projection on my.Contrato_Posicion;
  entity Precio_Base_Por_Fechas as projection on my.Precio_Base_Por_Fecha;
  entity Formula_Polinomicas as projection on my.Formula_Polinomica;
  @odata.draft.enabled
  entity Indices as projection on my.Indice;
  entity IndiceModifiaciones as projection on my.Indice_Modificacion;
}