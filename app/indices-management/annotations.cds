using polinomicasSrv as service from '../../srv/service';
annotate service.Indices with @(
    UI.FieldGroup #GeneratedGroup : {
        $Type : 'UI.FieldGroupType',
        Data : [
            {
                $Type : 'UI.DataField',
                Label : 'Descripción',
                Value : descripcion,
            },
            {
                $Type : 'UI.DataField',
                Value : moneda_code,
            },
            {
                $Type : 'UI.DataField',
                Value : tipoIndice_ID,
                Label : 'Tipo Indice',
            },
        ],
    },
    UI.Facets : [
        {
            $Type : 'UI.ReferenceFacet',
            ID : 'GeneratedFacet1',
            Label : 'General Information',
            Target : '@UI.FieldGroup#GeneratedGroup',
        },
        {
            $Type : 'UI.ReferenceFacet',
            Label : 'Modificación',
            ID : 'Modificacin',
            Target : 'indice_Modificacions/@UI.LineItem#Modificacin',
        },
    ],
    UI.LineItem : [
        {
            $Type : 'UI.DataField',
            Label : 'Descripción',
            Value : descripcion,
        },
    ],
    UI.HeaderInfo : {
        TypeName : 'Indice',
        TypeNamePlural : 'Indices',
    },
    UI.SelectionPresentationVariant #tableView : {
        $Type : 'UI.SelectionPresentationVariantType',
        PresentationVariant : {
            $Type : 'UI.PresentationVariantType',
            Visualizations : [
                '@UI.LineItem',
            ],
        },
        SelectionVariant : {
            $Type : 'UI.SelectionVariantType',
            SelectOptions : [
            ],
        },
        Text : 'Indices',
    },
);

annotate service.IndiceModifiaciones with @(
    UI.LineItem #IndiceModificaciones : [
        {
            $Type : 'UI.DataField',
            Value : porcentaje,
            Label : 'porcentaje',
        },
        {
            $Type : 'UI.DataField',
            Value : time,
            Label : 'time',
        },
    ],
    UI.LineItem #Modificacin : [
        {
            $Type : 'UI.DataField',
            Value : porcentaje,
            Label : '{i18n>Porcentaje}',
        },
        {
            $Type : 'UI.DataField',
            Value : time,
            Label : '{i18n>Fecha}',
        },
        {
            $Type : 'UI.DataField',
            Value : valor,
            Label : 'valor',
        },
    ],
);

annotate service.Indices with {
    ID @Common.FieldControl : #ReadOnly
};

annotate service.Polinomica with @(
    UI.LineItem #tableView : [
        {
            $Type : 'UI.DataField',
            Value : descripcion,
            Label : 'Descripción',
        },
    ],
    UI.SelectionPresentationVariant #tableView : {
        $Type : 'UI.SelectionPresentationVariantType',
        PresentationVariant : {
            $Type : 'UI.PresentationVariantType',
            Visualizations : [
                '@UI.LineItem#tableView',
            ],
        },
        SelectionVariant : {
            $Type : 'UI.SelectionVariantType',
            SelectOptions : [
            ],
        },
        Text : 'Polinomica',
    },
    UI.Facets : [
        {
            $Type : 'UI.ReferenceFacet',
            Label : 'General',
            ID : 'General',
            Target : '@UI.FieldGroup#General',
        },
        {
            $Type : 'UI.ReferenceFacet',
            Label : 'Formula',
            ID : 'Formula',
            Target : 'formula_Polinomicas/@UI.LineItem#Formula',
        },
    ],
    UI.HeaderInfo : {
        Title : {
            $Type : 'UI.DataField',
            Value : descripcion,
        },
        TypeName : 'Polinomica',
        TypeNamePlural : 'Polinomicas',
    },
    UI.FieldGroup #General : {
        $Type : 'UI.FieldGroupType',
        Data : [
            {
                $Type : 'UI.DataField',
                Value : descripcion,
                Label : 'Descripción',
            },
        ],
    },
);

annotate service.Formula_Polinomicas with @(
    UI.LineItem #Formula : [
        {
            $Type : 'UI.DataField',
            Value : indice_ID,
            Label : 'Indice',
        },
        {
            $Type : 'UI.DataField',
            Value : porcentaje_incidencia,
            Label : 'Porcentaje Incidencia',
        },
    ]
);

annotate service.Formula_Polinomicas with {
    indice @(
        Common.ValueList : {
            $Type : 'Common.ValueListType',
            CollectionPath : 'IndiceValueHelp',
            Parameters : [
                {
                    $Type : 'Common.ValueListParameterInOut',
                    LocalDataProperty : indice_ID,
                    ValueListProperty : 'ID',
                },
            ],
            Label : 'Indice',
        },
        Common.ValueListWithFixedValues : true,
        Common.Text : indice.descripcion,
        Common.Text.@UI.TextArrangement : #TextOnly,
)};

annotate service.IndiceValueHelp with {
    ID @(
        Common.Text : descripcion,
        Common.Text.@UI.TextArrangement : #TextOnly,
)};

annotate service.Monedas with {
    code @(
        Common.Text : descr,
        Common.Text.@UI.TextArrangement : #TextOnly,
)};

annotate service.Indices with {
    moneda @(
        Common.ValueListWithFixedValues : true,
        Common.ValueList : {
            $Type : 'Common.ValueListType',
            CollectionPath : 'Monedas',
            Parameters : [
                {
                    $Type : 'Common.ValueListParameterInOut',
                    LocalDataProperty : moneda_code,
                    ValueListProperty : 'code',
                },
            ],
            Label : 'Moneda',
        },
    )
};

annotate service.Indices with {
    tipoIndice @(
        Common.ValueList : {
            $Type : 'Common.ValueListType',
            CollectionPath : 'TipoIndiceValueHelp',
            Parameters : [
                {
                    $Type : 'Common.ValueListParameterInOut',
                    LocalDataProperty : tipoIndice_ID,
                    ValueListProperty : 'ID',
                },
            ],
            Label : 'Tipo Indice',
        },
        Common.ValueListWithFixedValues : true,
        Common.Text : tipoIndice.descripcion,
        Common.Text.@UI.TextArrangement : #TextOnly,
)};

annotate service.TipoIndiceValueHelp with {
    ID @(
        Common.Text : descripcion,
        Common.Text.@UI.TextArrangement : #TextOnly,
)};

