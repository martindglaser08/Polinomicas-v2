using polinomicasSrv as service from '../../srv/service';
using from '../annotations';

annotate service.Contratos with @(
    UI.Facets : [
        {
            $Type : 'UI.ReferenceFacet',
            ID : 'Main',
            Label : 'General Information',
            Target : '@UI.FieldGroup#Main',
        },
        {
            $Type : 'UI.ReferenceFacet',
            Label : 'Posiciones',
            ID : 'Posiciones',
            Target : 'contrato_Posicions/@UI.LineItem#Posiciones',
        },
    ],
    UI.FieldGroup #Posiciones : {
        $Type : 'UI.FieldGroupType',
        Data : [
        ],
    },
    UI.DataPoint #fechaInicio : {
        Value : fechaInicio,
        Title : '{i18n>FechaDeInicio}',
    },
    UI.FieldGroup #Main : {
        $Type : 'UI.FieldGroupType',
        Data : [
            {
                $Type : 'UI.DataField',
                Value : numeroContrato,
            },
            {
                $Type : 'UI.DataField',
                Value : fechaInicio,
            },
            {
                $Type : 'UI.DataField',
                Value : fechaFin,
            },
            {
                $Type : 'UI.DataField',
                Value : montoTotal,
            },
            {
                $Type : 'UI.DataField',
                Value : estado,
            },
            {
                $Type : 'UI.DataField',
                Value : polinomica_ID,
                Label : 'Polinómica',
            },
        ],
    },
);

annotate service.Contrato_Posicions with @(
    UI.LineItem #Posiciones : [
        {
            $Type : 'UI.DataField',
            Value : cantidad,
            Label : 'cantidad',
        },
        {
            $Type : 'UI.DataField',
            Value : descripcion,
            Label : 'descripcion',
        },
    ],
    UI.Facets : [
        {
            $Type : 'UI.ReferenceFacet',
            Label : 'General',
            ID : 'General',
            Target : '@UI.FieldGroup#General',
        },
        {
            $Type : 'UI.ReferenceFacet',
            Label : 'Historico Precios',
            ID : 'HistoricoPrecios',
            Target : 'historico_Precios/@UI.LineItem#HistoricoPrecios',
        },
    ],
    UI.FieldGroup #General : {
        $Type : 'UI.FieldGroupType',
        Data : [
            {
                $Type : 'UI.DataField',
                Value : descripcion,
                Label : '{i18n>Descripcin}',
            },
            {
                $Type : 'UI.DataField',
                Value : cantidad,
                Label : '{i18n>Cantidad}',
            },
            {
                $Type : 'UI.DataField',
                Value : polinomica_ID,
                Label : 'Polinómica',
            },
        ],
    },
    UI.HeaderInfo : {
        TypeName : '{i18n>ContratoPosicin}',
        TypeNamePlural : '{i18n>ContratoPosicines}',
        Title : {
            $Type : 'UI.DataField',
            Value : descripcion,
        },
    },
);


annotate service.Indices with {
    ID @Common.Text : descripcion
};






annotate service.Historico_Precios with @(
    UI.LineItem #HistoricoPrecios : [
        {
            $Type : 'UI.DataField',
            Value : fecha,
            Label : 'fecha',
        },
        {
            $Type : 'UI.DataField',
            Value : porcentajeAplicadoSobreUlitmoRegistro,
            Label : 'porcentajeAplicadoSobreUlitmoRegistro',
        },
        {
            $Type : 'UI.DataField',
            Value : precio,
            Label : 'precio',
        },
    ]
);

annotate service.Historico_Precios with {
    fecha @Common.FieldControl : #ReadOnly
};

annotate service.Historico_Precios with {
    porcentajeAplicadoSobreUlitmoRegistro @Common.FieldControl : #ReadOnly
};

annotate service.Historico_Precios with {
    precio @Common.FieldControl : #ReadOnly
};

annotate service.Contratos with {
    polinomica @(
        Common.ValueList : {
            $Type : 'Common.ValueListType',
            CollectionPath : 'PolinomicaValueHelp',
            Parameters : [
                {
                    $Type : 'Common.ValueListParameterInOut',
                    LocalDataProperty : polinomica_ID,
                    ValueListProperty : 'ID',
                },
            ],
            Label : 'Polinomica',
        },
        Common.ValueListWithFixedValues : true,
        Common.Text : polinomica.descripcion,
        Common.Text.@UI.TextArrangement : #TextOnly,
)};

annotate service.PolinomicaValueHelp with {
    ID @Common.Text : descripcion
};

annotate service.Contrato_Posicions with {
    polinomica @(
        Common.ValueList : {
            $Type : 'Common.ValueListType',
            CollectionPath : 'PolinomicaValueHelp',
            Parameters : [
                {
                    $Type : 'Common.ValueListParameterInOut',
                    LocalDataProperty : polinomica_ID,
                    ValueListProperty : 'ID',
                },
            ],
            Label : 'Polinomica',
        },
        Common.ValueListWithFixedValues : true,
        Common.Text : polinomica.descripcion,
        Common.Text.@UI.TextArrangement : #TextOnly,
)};

annotate service.Polinomica with {
    ID @Common.Text : descripcion
};

