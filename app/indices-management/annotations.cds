using polinomicasSrv as service from '../../srv/service';
annotate service.Indices with @(
    UI.FieldGroup #GeneratedGroup : {
        $Type : 'UI.FieldGroupType',
        Data : [
            {
                $Type : 'UI.DataField',
                Label : 'descripcion',
                Value : descripcion,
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
    ],
    UI.LineItem : [
        {
            $Type : 'UI.DataField',
            Label : 'descripcion',
            Value : descripcion,
        },
    ],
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
    ]
);

annotate service.Indices with {
    ID @Common.FieldControl : #ReadOnly
};

