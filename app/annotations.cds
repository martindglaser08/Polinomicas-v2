using { polinomicasSrv } from '../srv/service.cds';

annotate polinomicasSrv.Contratos with @UI.HeaderInfo: { TypeName: 'Contrato', TypeNamePlural: 'Contratos', Title: { Value: numeroContrato } };
annotate polinomicasSrv.Contratos with {
  ID @UI.Hidden @Common.Text: { $value: numeroContrato, ![@UI.TextArrangement]: #TextOnly }
};
annotate polinomicasSrv.Contratos with @UI.Identification: [{ Value: numeroContrato }];
annotate polinomicasSrv.Contratos with @UI.DataPoint #fechaInicio: {
  Value: fechaInicio,
  Title: 'Fecha de Inicio',
};
annotate polinomicasSrv.Contratos with @UI.DataPoint #estado: {
  Value: estado,
  Title: 'Estado',
};
annotate polinomicasSrv.Contratos with {
  numeroContrato @title: 'Número de Contrato';
  fechaInicio @title: 'Fecha de Inicio';
  fechaFin @title: 'Fecha de Fin';
  montoTotal @title: 'Monto Total';
  estado @title: 'Estado';
  createdAt @title: 'Created At';
  createdBy @title: 'Created By';
  modifiedAt @title: 'Modified At';
  modifiedBy @title: 'Modified By'
};

annotate polinomicasSrv.Contratos with {
  montoTotal @Measures.ISOCurrency: Currency_code
};

annotate polinomicasSrv.Contratos with @UI.LineItem: [
 { $Type: 'UI.DataField', Value: numeroContrato },
 { $Type: 'UI.DataField', Value: fechaInicio },
 { $Type: 'UI.DataField', Value: fechaFin },
 { $Type: 'UI.DataField', Value: montoTotal },
 { $Type: 'UI.DataField', Value: estado }
];

annotate polinomicasSrv.Contratos with @UI.FieldGroup #Main: {
  $Type: 'UI.FieldGroupType', Data: [
 { $Type: 'UI.DataField', Value: numeroContrato },
 { $Type: 'UI.DataField', Value: fechaInicio },
 { $Type: 'UI.DataField', Value: fechaFin },
 { $Type: 'UI.DataField', Value: montoTotal },
 { $Type: 'UI.DataField', Value: estado },
 { $Type: 'UI.DataField', Value: createdAt },
 { $Type: 'UI.DataField', Value: createdBy },
 { $Type: 'UI.DataField', Value: modifiedAt },
 { $Type: 'UI.DataField', Value: modifiedBy }
  ]
};

annotate polinomicasSrv.Contratos with @UI.HeaderFacets: [
 { $Type : 'UI.ReferenceFacet', Target : '@UI.DataPoint#fechaInicio' },
 { $Type : 'UI.ReferenceFacet', Target : '@UI.DataPoint#estado' }
];

annotate polinomicasSrv.Contratos with @UI.Facets: [
  { $Type: 'UI.ReferenceFacet', ID: 'Main', Label: 'General Information', Target: '@UI.FieldGroup#Main' }
];

annotate polinomicasSrv.Contratos with @UI.SelectionFields: [
  numeroContrato
];

annotate polinomicasSrv.Indices with {
  ID @UI.Hidden : true;
};

annotate polinomicasSrv.Polinomica with {
  ID @UI.Hidden : true;
};