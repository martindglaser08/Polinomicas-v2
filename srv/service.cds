using { SalesOrder_SimulateA2X } from './external/SalesOrder_SimulateA2X.cds';
using { Polinomicas as my } from '../db/schema.cds';

@path: '/service/polinomicas'
@requires: 'authenticated-user'
service polinomicasSrv {

  // Contratos
  @odata.draft.enabled
  entity Contratos as projection on my.Contrato {
    *,
    polinomica,                 // asociación
    contrato_Posicions          // composición
  };

  // Contrato_Posicion
  entity Contrato_Posicions as projection on my.Contrato_Posicion {
    *,
    contrato,                   // asociación inversa
    polinomica,                 // asociación a polinómica
    historico_Precios           // composición
  };



  //   @UI.PresentationVariant: {
  //     sortOrder : [
  //         { property : 'fecha', descending : true },
  //         { property : 'ID', descending : false }
  //     ],
  //     visualizations : ['@UI.LineItem#HistoricoPrecios'] 
  // }

  // Historico_Precios
  entity Historico_Precios as projection on my.Historico_Precios {
    *,
    contrato_Posicion
  }order by fecha desc;

  // Polinómica
  @odata.draft.enabled
  @cds.redirection.target
  @requires: 'Admin'
  entity Polinomica as projection on my.Polinomica {
    *,
    formula_Polinomicas
  };

  // Fórmulas
  @requires: 'Admin'
  entity Formula_Polinomicas as projection on my.Formula_Polinomica {
    *,
    indice,
    polinomica
  };

  // Índices
  @odata.draft.enabled
  @cds.redirection.target
  @requires: 'Admin'
  entity Indices as projection on my.Indice {
    *,
    moneda,
    tipoIndice,
    indice_Modificacions
  };

  // Modificaciones
  @requires: 'Admin'
  entity IndiceModifiaciones as projection on my.Indice_Modificacion {
    *,
    indice
  };

  // Tipos
  @cds.redirection.target
  entity TiposIndice as projection on my.TipoIndice {
    *
  };

  // Monedas
  entity Monedas as projection on my.Moneda {
    *
  };

  // ValueHelps
  @readonly
  entity PolinomicaValueHelp as projection on my.Polinomica { key ID, descripcion };

  @readonly
  entity TipoIndiceValueHelp as projection on my.TipoIndice { key ID, descripcion };

  @readonly
  @Capabilities.Insertable: false
  entity IndiceValueHelp as projection on my.Indice { key ID, descripcion };

 
  action recalcularPosicion(posicionId : UUID) returns { success : Boolean; };

  action recalcularContrato(contratoId : UUID) returns RecalculationSummary; // <--- LÍNEA AÑADIDA

  action recalcularTodo() returns RecalculationSummary;

  action obtenerValorDolarNacion() returns {success : Boolean}

  action obtenerIPC() returns {success : Boolean}

    // --- TIPOS PERSONALIZADOS PARA RESPUESTAS DE ACCIONES ---

    type RecalculationSummary {
        message    : String;
        total      : Integer;
        success    : Integer;
        noChange   : Integer;
        errors     : Integer;
    };
}

