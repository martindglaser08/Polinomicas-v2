namespace Polinomicas;

using { SalesOrder_SimulateA2X } from '../srv/external/SalesOrder_SimulateA2X.cds';

using
{
    cuid,
    managed,
    Currency
}
from '@sap/cds/common';

entity Moneda : cuid
{
    key code : String(3);
    descr : localized String(255);
    symbol : String(5);
}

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
    polinomica : Association to one Polinomica;
    fechaPrecioBase : Date;
}

annotate Contrato with @assert.unique :
{
    numeroContrato : [ numeroContrato ],
};

entity Contrato_Posicion : cuid
{
    descripcion : String(100);
    cantidad : Integer;
    contrato : Association to one Contrato;
    polinomica : Association to one Polinomica;
    historico_Precios : Composition of many Historico_Precios on historico_Precios.contrato_Posicion = $self;
    precioBase : Decimal;
}

entity Historico_Precios
{
    key ID : UUID;
    precio : Decimal;
    fecha : DateTime;
    porcentajeAplicadoSobreUlitmoRegistro : Decimal;
    contrato_Posicion : Association to one Contrato_Posicion;
}

entity Formula_Polinomica
{
    key ID : UUID;
    porcentaje_incidencia : Decimal;
    indice : Association to one Indice;
    polinomica : Association to one Polinomica;
}

entity Indice : cuid, managed
{
    descripcion : String(100)
        @mandatory;
    indice_Modificacions : Composition of many Indice_Modificacion on indice_Modificacions.indice = $self;
    moneda : Currency;
    tipoIndice : Association to one TipoIndice;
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
    valor : Decimal;
}

entity Polinomica
{
    key ID : UUID;
    formula_Polinomicas : Composition of many Formula_Polinomica on formula_Polinomicas.polinomica = $self;
    descripcion : String(100);
}

entity TipoIndice
{
    key ID : Integer;
    descripcion : String(100);
}
