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
            Label : 'Precio Base por Fechas',
            ID : 'PrecioBaseporFechas',
            Target : 'precio_Base_Por_Fechas/@UI.LineItem#PrecioBaseporFechas',
        }
    ],
    UI.FieldGroup #General : {
        $Type : 'UI.FieldGroupType',
        Data : [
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
    },
);

annotate service.Precio_Base_Por_Fechas with @(
    UI.LineItem #PrecioBaseporFechas : [
        {
            $Type : 'UI.DataField',
            Value : fecha,
            Label : 'fecha',
        },
        {
            $Type : 'UI.DataField',
            Value : precio,
            Label : 'precio',
        },
    ]
);


annotate service.Indices with {
    ID @Common.Text : descripcion
};

