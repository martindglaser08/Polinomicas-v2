using { Polinomicas as my } from '../db/schema.cds';

@path: '/service/polinomicas'
@requires: 'authenticated-user'
service polinomicasSrv {
  @odata.draft.enabled
  entity Contratos as projection on my.Contrato;
  entity Contrato_Posicions as projection on my.Contrato_Posicion;
  entity Historico_Precios as projection on my.Historico_Precios;

    @odata.draft.enabled
  @cds.redirection.target
  entity Polinomica as projection on my.Polinomica;
  entity Formula_Polinomicas as projection on my.Formula_Polinomica;



  @readonly
  @Capabilities.Insertable: false
  entity PolinomicaValueHelp as projection on my.Polinomica {
      key ID,
      descripcion
  };


  @odata.draft.enabled
  @cds.redirection.target
  entity Indices as projection on my.Indice;
  entity IndiceModifiaciones as projection on my.Indice_Modificacion;


    @readonly
    @Capabilities.Insertable: false
    entity IndiceValueHelp as projection on my.Indice {
        key ID,
        descripcion
    };
}