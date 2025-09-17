namespace Polinomicas;

using
{
    cuid,
    managed,
    Currency
}
from '@sap/cds/common';

entity Contrato : cuid, managed
{
    numeroContrato : String(50)
        @mandatory;
    fechaInicio : Date;
    fechaFin : Date;
    montoTotal : Decimal(10,2);
    Currency : Currency;
    estado : String(20);
    periodicidad_ajuste : Decimal;
    unidad_medida_periodicidad : String(100);
    contrato_Posicions : Composition of many Contrato_Posicion on contrato_Posicions.contrato = $self;
}

annotate Contrato with @assert.unique :
{
    numeroContrato : [ numeroContrato ],
};

entity Contrato_Posicion : cuid
{
    descripcion : String(100);
    cantidad : Integer;
    precio_Base_Por_Fechas : Composition of many Precio_Base_Por_Fecha on precio_Base_Por_Fechas.contrato_Posicion = $self;
    contrato : Association to one Contrato;
    formula_Polinomicas : Composition of many Formula_Polinomica on formula_Polinomicas.contrato_Posicion = $self;
}

entity Precio_Base_Por_Fecha
{
    key ID : UUID;
    precio : Decimal;
    fecha : DateTime;
    contrato_Posicion : Association to one Contrato_Posicion;
}

entity Formula_Polinomica
{
    key ID : UUID;
    porcentaje_incidencia : Decimal;
    indice : Association to one Indice;
    contrato_Posicion : Association to one Contrato_Posicion;
}

entity Indice : cuid, managed
{
    descripcion : String(100) @mandatory;
    indice_Modificacions : Composition of many Indice_Modificacion on indice_Modificacions.indice = $self;
}

annotate Indice with @assert.unique :
{
    descripcion : [ descripcion ],
};

entity Indice_Modificacion
{
    key ID : UUID;
    indice : Association to one Indice;
    porcentaje : Decimal;
    time : DateTime;
}
