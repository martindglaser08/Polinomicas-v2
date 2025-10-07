/* checksum : bb6ef28b6f44c0dabc79fcb8427c29f8 */
@cds.external : true
@m.IsDefaultEntityContainer : 'true'
@sap.message.scope.supported : 'true'
@sap.supported.formats : 'atom json xlsx'
service SalesOrder_SimulateA2X {
  @cds.external : true
  @cds.persistence.skip : true
  @sap.creatable : 'false'
  @sap.updatable : 'false'
  @sap.deletable : 'false'
  @sap.content.version : '1'
  @sap.label : 'Sales Order Credit Simulation (API)'
  entity A_SalesOrderCreditSimulation {
    @sap.display.format : 'UpperCase'
    @sap.label : 'Sales Order'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    key SalesOrder : String(10) not null;
    @sap.display.format : 'UpperCase'
    @sap.label : 'Credit Status'
    @sap.quickinfo : 'Overall Status of Credit Checks'
    TotalCreditCheckStatus : String(1);
    to_SalesOrder : Association to A_SalesOrderSimulation {  };
  };

  @cds.external : true
  @cds.persistence.skip : true
  @sap.creatable : 'false'
  @sap.updatable : 'false'
  @sap.deletable : 'false'
  @sap.content.version : '1'
  @sap.label : 'Sales Order Item Partner Sim (API)'
  entity A_SalesOrderItemPartnerSimln {
    @sap.display.format : 'UpperCase'
    @sap.label : 'Sales Order'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    key SalesOrder : String(10) not null;
    @sap.display.format : 'NonNegative'
    @sap.label : 'Item'
    @sap.quickinfo : 'Sales Order Item'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    key SalesOrderItem : String(6) not null;
    @sap.display.format : 'UpperCase'
    @sap.label : 'Partner Function'
    key PartnerFunction : String(2) not null;
    @sap.display.format : 'UpperCase'
    @sap.label : 'Partner Function'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    PartnerFunctionInternalCode : String(2);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Customer'
    @sap.quickinfo : 'Customer Number'
    Customer : String(10);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Supplier'
    @sap.quickinfo : 'Account Number of Supplier'
    Supplier : String(10);
    @sap.display.format : 'NonNegative'
    @sap.label : 'Personnel Number'
    Personnel : String(8);
    @sap.display.format : 'NonNegative'
    @sap.label : 'Contact Person'
    @sap.quickinfo : 'Number of Contact Person'
    ContactPerson : String(10);
    @sap.label : 'Work Agreement ID'
    WorkAssignmentExternalID : String(100);
    @sap.display.format : 'UpperCase'
    @sap.label : 'VAT Registration No.'
    @sap.quickinfo : 'VAT Registration Number'
    VATRegistration : String(20);
    to_SalesOrder : Association to A_SalesOrderSimulation {  };
    to_SalesOrderItem : Association to A_SalesOrderItemSimulation {  };
  };

  @cds.external : true
  @cds.persistence.skip : true
  @sap.creatable : 'false'
  @sap.updatable : 'false'
  @sap.deletable : 'false'
  @sap.content.version : '1'
  @sap.label : 'Sales Order Item Simulation (API)'
  entity A_SalesOrderItemSimulation {
    @sap.display.format : 'UpperCase'
    @sap.label : 'Sales Order'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    key SalesOrder : String(10) not null;
    @sap.display.format : 'NonNegative'
    @sap.text : 'SalesOrderItemText'
    @sap.label : 'Item'
    @sap.quickinfo : 'Sales Order Item'
    key SalesOrderItem : String(6) not null;
    @sap.display.format : 'NonNegative'
    @sap.label : 'Higher-Level Item'
    @sap.quickinfo : 'Higher-Level Item in Bill of Material Structures'
    HigherLevelItem : String(6);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Usage of HL Item'
    @sap.quickinfo : 'ID for higher-level item usage'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    HigherLevelItemUsage : String(1);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Item Category'
    @sap.quickinfo : 'Sales Document Item Category'
    SalesOrderItemCategory : String(4);
    @sap.label : 'Item Description'
    @sap.quickinfo : 'Short Text for Sales Order Item'
    SalesOrderItemText : String(40);
    @sap.label : 'Customer Reference'
    PurchaseOrderByCustomer : String(35);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Material'
    @sap.quickinfo : 'Material Number'
    Material : String(40);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Customer Material'
    @sap.quickinfo : 'Material Number Used by Customer'
    MaterialByCustomer : String(35);
    @sap.display.format : 'Date'
    @sap.label : 'Pricing Date'
    @sap.quickinfo : 'Date for Pricing and Exchange Rate'
    PricingDate : Date;
    @sap.display.format : 'UpperCase'
    @sap.label : 'Pricing Ref. Matl'
    @sap.quickinfo : 'Pricing Reference Material'
    PricingReferenceMaterial : String(40);
    @sap.unit : 'RequestedQuantitySAPUnit'
    @sap.label : 'Requested Quantity'
    RequestedQuantity : Decimal(15, 3);
    @sap.label : 'Requested Qty Unit'
    @sap.quickinfo : 'Unit of the Requested Quantity'
    @sap.semantics : 'unit-of-measure'
    RequestedQuantityUnit : String(3);
    @sap.label : 'SAP Code Req. Qty'
    @sap.quickinfo : 'SAP Unit Code for Requested Quantity'
    @sap.semantics : 'unit-of-measure'
    RequestedQuantitySAPUnit : String(3);
    @sap.display.format : 'UpperCase'
    @sap.label : 'ISO Code Req. Qty'
    @sap.quickinfo : 'ISO Unit Code for Requested Quantity'
    RequestedQuantityISOUnit : String(3);
    @sap.label : 'Sales Unit'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    @sap.semantics : 'unit-of-measure'
    OrderQuantityUnit : String(3);
    @sap.label : 'SAP Order Quantity'
    @sap.quickinfo : 'SAP Unit Code for Order Quantity'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    @sap.semantics : 'unit-of-measure'
    OrderQuantitySAPUnit : String(3);
    @sap.display.format : 'UpperCase'
    @sap.label : 'ISO Order Quantity'
    @sap.quickinfo : 'ISO Unit Code for Order Quantity'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    OrderQuantityISOUnit : String(3);
    @sap.unit : 'OrderQuantitySAPUnit'
    @sap.label : 'Confirmed Quantity'
    @sap.quickinfo : 'Cumulative Confirmed Quantity in Sales Unit'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    ConfdDelivQtyInOrderQtyUnit : Decimal(15, 3);
    @sap.unit : 'ItemWeightSAPUnit'
    @sap.label : 'Gross Weight'
    @sap.quickinfo : 'Gross Weight of the Item'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    ItemGrossWeight : Decimal(15, 3);
    @sap.unit : 'ItemWeightSAPUnit'
    @sap.label : 'Net Weight'
    @sap.quickinfo : 'Net Weight of the Item'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    ItemNetWeight : Decimal(15, 3);
    @sap.label : 'Unit of Weight'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    @sap.semantics : 'unit-of-measure'
    ItemWeightUnit : String(3);
    @sap.label : 'SAP Code Item Weight'
    @sap.quickinfo : 'SAP Unit Code for Item Weight'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    @sap.semantics : 'unit-of-measure'
    ItemWeightSAPUnit : String(3);
    @sap.display.format : 'UpperCase'
    @sap.label : 'ISO Code Item Weight'
    @sap.quickinfo : 'ISO Unit Code for Item Weight'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    ItemWeightISOUnit : String(3);
    @sap.unit : 'ItemVolumeSAPUnit'
    @sap.label : 'Volume'
    @sap.quickinfo : 'Volume of the item'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    ItemVolume : Decimal(15, 3);
    @sap.label : 'Volume Unit'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    @sap.semantics : 'unit-of-measure'
    ItemVolumeUnit : String(3);
    @sap.label : 'SAP Code f Item Vol.'
    @sap.quickinfo : 'SAP Unit Code for Item Volume'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    @sap.semantics : 'unit-of-measure'
    ItemVolumeSAPUnit : String(3);
    @sap.display.format : 'UpperCase'
    @sap.label : 'ISO Unit Item Volume'
    @sap.quickinfo : 'ISO Unit Code for Item Volume'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    ItemVolumeISOUnit : String(3);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Material Entered'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    OriginallyRequestedMaterial : String(40);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Document Currency'
    @sap.quickinfo : 'SD Document Currency'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    @sap.semantics : 'currency-code'
    TransactionCurrency : String(5);
    @sap.unit : 'TransactionCurrency'
    @sap.label : 'Net Value'
    @sap.quickinfo : 'Net Value of the Document Item in Document Currency'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    NetAmount : Decimal(16, 3);
    @sap.unit : 'TransactionCurrency'
    @sap.label : 'Tax Amount'
    @sap.quickinfo : 'Tax Amount in Document Currency'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    TaxAmount : Decimal(14, 3);
    @sap.unit : 'TransactionCurrency'
    @sap.label : 'Cost'
    @sap.quickinfo : 'Cost in Document Currency'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    CostAmount : Decimal(14, 3);
    @sap.unit : 'TransactionCurrency'
    @sap.label : 'Subtotal 1'
    @sap.quickinfo : 'Subtotal 1 from Pricing Procedure for Price Element'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    Subtotal1Amount : Decimal(14, 3);
    @sap.unit : 'TransactionCurrency'
    @sap.label : 'Subtotal 2'
    @sap.quickinfo : 'Subtotal 2 from Pricing Procedure for Price Element'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    Subtotal2Amount : Decimal(14, 3);
    @sap.unit : 'TransactionCurrency'
    @sap.label : 'Subtotal 3'
    @sap.quickinfo : 'Subtotal 3 from Pricing Procedure for Price Element'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    Subtotal3Amount : Decimal(14, 3);
    @sap.unit : 'TransactionCurrency'
    @sap.label : 'Subtotal 4'
    @sap.quickinfo : 'Subtotal 4 from Pricing Procedure for Price Element'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    Subtotal4Amount : Decimal(14, 3);
    @sap.unit : 'TransactionCurrency'
    @sap.label : 'Subtotal 5'
    @sap.quickinfo : 'Subtotal 5 from Pricing Procedure for Price Element'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    Subtotal5Amount : Decimal(14, 3);
    @sap.unit : 'TransactionCurrency'
    @sap.label : 'Subtotal 6'
    @sap.quickinfo : 'Subtotal 6 from Pricing Procedure for Price Element'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    Subtotal6Amount : Decimal(14, 3);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Substitution Reason'
    @sap.quickinfo : 'Reason for Material Substitution'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    MaterialSubstitutionReason : String(4);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Material Group'
    MaterialGroup : String(9);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Product Price Group'
    MaterialPricingGroup : String(2);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Batch'
    @sap.quickinfo : 'Batch Number'
    Batch : String(10);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Plant'
    @sap.quickinfo : 'Plant (Own or External)'
    Plant : String(4);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Storage Location'
    StorageLocation : String(4);
    @sap.display.format : 'NonNegative'
    @sap.label : 'Delivery Group'
    @sap.quickinfo : 'Delivery Group (Items are delivered together)'
    DeliveryGroup : String(3);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Shipping Point'
    @sap.quickinfo : 'Shipping Point / Receiving Point'
    ShippingPoint : String(4);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Shipping Type'
    ShippingType : String(2);
    @sap.display.format : 'NonNegative'
    @sap.label : 'Delivery Priority'
    DeliveryPriority : String(2);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Incoterms'
    @sap.quickinfo : 'Incoterms (Part 1)'
    IncotermsClassification : String(3);
    @sap.label : 'Incoterms (Part 2)'
    IncotermsTransferLocation : String(28);
    @sap.label : 'Incoterms Location 1'
    IncotermsLocation1 : String(70);
    @sap.label : 'Incoterms Location 2'
    IncotermsLocation2 : String(70);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Tax Classifc. Mat.'
    @sap.quickinfo : 'Tax Classification for Material'
    ProductTaxClassification1 : String(1);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Tax Classifc. Mat.'
    @sap.quickinfo : 'Tax Classification for Material'
    ProductTaxClassification2 : String(1);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Tax Classifc. Mat.'
    @sap.quickinfo : 'Tax Classification for Material'
    ProductTaxClassification3 : String(1);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Tax Classifc. Mat.'
    @sap.quickinfo : 'Tax Classification for Material'
    ProductTaxClassification4 : String(1);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Tax Classifc. Mat.'
    @sap.quickinfo : 'Tax Classification for Material'
    ProductTaxClassification5 : String(1);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Tax Classifc. Mat.'
    @sap.quickinfo : 'Tax Classification for Material'
    ProductTaxClassification6 : String(1);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Tax Classifc. Mat.'
    @sap.quickinfo : 'Tax Classification for Material'
    ProductTaxClassification7 : String(1);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Tax Classifc. Mat.'
    @sap.quickinfo : 'Tax Classification for Material'
    ProductTaxClassification8 : String(1);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Tax Classifc. Mat.'
    @sap.quickinfo : 'Tax Classification for Material'
    ProductTaxClassification9 : String(1);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Reference Document'
    @sap.quickinfo : 'Document Number of Reference Document'
    ReferenceSDDocument : String(10);
    @sap.display.format : 'NonNegative'
    @sap.label : 'Reference Item'
    @sap.quickinfo : 'Item Number of the Reference Item'
    ReferenceSDDocumentItem : String(6);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Terms of Payment'
    @sap.quickinfo : 'Key for Terms of Payment'
    CustomerPaymentTerms : String(4);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Reason for Rejection'
    @sap.quickinfo : 'Reason for Rejection of Sales Documents'
    SalesDocumentRjcnReason : String(2);
    to_Partner : Association to many A_SalesOrderItemPartnerSimln {  };
    to_PricingElement : Association to many A_SalesOrderItmPrcgElmntSimln {  };
    to_SalesOrder : Association to A_SalesOrderSimulation {  };
    to_ScheduleLine : Association to many A_SalesOrderScheduleLineSimln {  };
  };

  @cds.external : true
  @cds.persistence.skip : true
  @sap.creatable : 'false'
  @sap.updatable : 'false'
  @sap.deletable : 'false'
  @sap.content.version : '1'
  @sap.label : 'Sales Order Item Pricing Elmnt Sim (API)'
  entity A_SalesOrderItmPrcgElmntSimln {
    @sap.display.format : 'UpperCase'
    @sap.label : 'Sales Order'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    key SalesOrder : String(10) not null;
    @sap.display.format : 'NonNegative'
    @sap.label : 'Item'
    @sap.quickinfo : 'Sales Order Item'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    key SalesOrderItem : String(6) not null;
    @sap.display.format : 'NonNegative'
    @sap.label : 'Step Number'
    key PricingProcedureStep : String(3) not null;
    @sap.display.format : 'NonNegative'
    @sap.label : 'Counter'
    @sap.quickinfo : 'Condition Counter'
    key PricingProcedureCounter : String(3) not null;
    @sap.display.format : 'UpperCase'
    @sap.label : 'Condition Type'
    ConditionType : String(4);
    @sap.display.format : 'Date'
    @sap.label : 'Condition Pricing Date'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    PriceConditionDeterminationDte : Date;
    @sap.display.format : 'UpperCase'
    @sap.label : 'Calculation Type'
    @sap.quickinfo : 'Calculation Type for Condition'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    ConditionCalculationType : String(3);
    @sap.label : 'Condition Basis'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    ConditionBaseValue : Decimal(24, 9);
    @sap.label : 'Amount'
    @sap.quickinfo : 'Condition Amount or Percentage'
    ConditionRateValue : Decimal(24, 9);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Currency'
    @sap.quickinfo : 'Currency Key'
    @sap.semantics : 'currency-code'
    ConditionCurrency : String(5);
    @sap.unit : 'ConditionQuantitySAPUnit'
    @sap.label : 'Pricing Unit'
    @sap.quickinfo : 'Condition Pricing Unit'
    ConditionQuantity : Decimal(5, 0);
    @sap.label : 'Condition Unit'
    @sap.quickinfo : 'Condition Unit in the Document'
    @sap.semantics : 'unit-of-measure'
    ConditionQuantityUnit : String(3);
    @sap.label : 'SAP Condition Qty'
    @sap.quickinfo : 'SAP Unit Code for Condition Quantity'
    @sap.semantics : 'unit-of-measure'
    ConditionQuantitySAPUnit : String(3);
    @sap.display.format : 'UpperCase'
    @sap.label : 'ISO Condition Qty'
    @sap.quickinfo : 'ISO Unit Code for Condition Quantity'
    ConditionQuantityISOUnit : String(3);
    @sap.label : 'Statistical'
    @sap.quickinfo : 'Condition is used for statistics'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    ConditionIsForStatistics : Boolean;
    @sap.display.format : 'UpperCase'
    @sap.label : 'Condition Origin'
    @sap.quickinfo : 'Origin of the Condition'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    ConditionOrigin : String(1);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Group Condition'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    IsGroupCondition : String(1);
    @sap.unit : 'TransactionCurrency'
    @sap.label : 'Condition Value'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    ConditionAmount : Decimal(16, 3);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Document Currency'
    @sap.quickinfo : 'SD Document Currency'
    @sap.semantics : 'currency-code'
    TransactionCurrency : String(5);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Inactive Condition'
    @sap.quickinfo : 'Condition is Inactive'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    ConditionInactiveReason : String(1);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Condition Class'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    ConditionClass : String(1);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Scale Basis'
    @sap.quickinfo : 'Scale Basis Indicator'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    PricingScaleBasis : String(3);
    @sap.label : 'Scale Base Val.'
    @sap.quickinfo : 'Scale Base Value'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    ConditionScaleBasisValue : Decimal(24, 9);
    @sap.label : 'Changed Manually'
    @sap.quickinfo : 'Condition Changed Manually'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    ConditionIsManuallyChanged : Boolean;
    to_SalesOrder : Association to A_SalesOrderSimulation {  };
    to_SalesOrderItem : Association to A_SalesOrderItemSimulation {  };
  };

  @cds.external : true
  @cds.persistence.skip : true
  @sap.creatable : 'false'
  @sap.updatable : 'false'
  @sap.deletable : 'false'
  @sap.content.version : '1'
  @sap.label : 'Sales Order Partner Simulation (API)'
  entity A_SalesOrderPartnerSimulation {
    @sap.display.format : 'UpperCase'
    @sap.label : 'Sales Order'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    key SalesOrder : String(10) not null;
    @sap.display.format : 'UpperCase'
    @sap.label : 'Partner Function'
    key PartnerFunction : String(2) not null;
    @sap.display.format : 'UpperCase'
    @sap.label : 'Partner Function'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    PartnerFunctionInternalCode : String(2);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Customer'
    @sap.quickinfo : 'Customer Number'
    Customer : String(10);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Supplier'
    @sap.quickinfo : 'Account Number of Supplier'
    Supplier : String(10);
    @sap.display.format : 'NonNegative'
    @sap.label : 'Personnel Number'
    Personnel : String(8);
    @sap.display.format : 'NonNegative'
    @sap.label : 'Contact Person'
    @sap.quickinfo : 'Number of Contact Person'
    ContactPerson : String(10);
    @sap.label : 'Work Agreement ID'
    WorkAssignmentExternalID : String(100);
    @sap.display.format : 'UpperCase'
    @sap.label : 'VAT Registration No.'
    @sap.quickinfo : 'VAT Registration Number'
    VATRegistration : String(20);
    to_SalesOrder : Association to A_SalesOrderSimulation {  };
  };

  @cds.external : true
  @cds.persistence.skip : true
  @sap.creatable : 'false'
  @sap.updatable : 'false'
  @sap.deletable : 'false'
  @sap.content.version : '1'
  @sap.label : 'Sales Order Pricing Elmnt Sim (API)'
  entity A_SalesOrderPrcgElmntSimln {
    @sap.display.format : 'UpperCase'
    @sap.label : 'Sales Order'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    key SalesOrder : String(10) not null;
    @sap.display.format : 'NonNegative'
    @sap.label : 'Step Number'
    key PricingProcedureStep : String(3) not null;
    @sap.display.format : 'NonNegative'
    @sap.label : 'Counter'
    @sap.quickinfo : 'Condition Counter'
    key PricingProcedureCounter : String(3) not null;
    @sap.display.format : 'UpperCase'
    @sap.label : 'Condition Type'
    ConditionType : String(4);
    @sap.display.format : 'Date'
    @sap.label : 'Condition Pricing Date'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    PriceConditionDeterminationDte : Date;
    @sap.display.format : 'UpperCase'
    @sap.label : 'Calculation Type'
    @sap.quickinfo : 'Calculation Type for Condition'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    ConditionCalculationType : String(3);
    @sap.label : 'Condition Basis'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    ConditionBaseValue : Decimal(24, 9);
    @sap.label : 'Amount'
    @sap.quickinfo : 'Condition Amount or Percentage'
    ConditionRateValue : Decimal(24, 9);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Currency'
    @sap.quickinfo : 'Currency Key'
    @sap.semantics : 'currency-code'
    ConditionCurrency : String(5);
    @sap.unit : 'ConditionQuantitySAPUnit'
    @sap.label : 'Pricing Unit'
    @sap.quickinfo : 'Condition Pricing Unit'
    ConditionQuantity : Decimal(5, 0);
    @sap.label : 'Condition Unit'
    @sap.quickinfo : 'Condition Unit in the Document'
    @sap.semantics : 'unit-of-measure'
    ConditionQuantityUnit : String(3);
    @sap.label : 'SAP Condition Qty'
    @sap.quickinfo : 'SAP Unit Code for Condition Quantity'
    @sap.semantics : 'unit-of-measure'
    ConditionQuantitySAPUnit : String(3);
    @sap.display.format : 'UpperCase'
    @sap.label : 'ISO Condition Qty'
    @sap.quickinfo : 'ISO Unit Code for Condition Quantity'
    ConditionQuantityISOUnit : String(3);
    @sap.label : 'Statistical'
    @sap.quickinfo : 'Condition is used for statistics'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    ConditionIsForStatistics : Boolean;
    @sap.display.format : 'UpperCase'
    @sap.label : 'Condition Origin'
    @sap.quickinfo : 'Origin of the Condition'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    ConditionOrigin : String(1);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Group Condition'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    IsGroupCondition : String(1);
    @sap.unit : 'TransactionCurrency'
    @sap.label : 'Condition Value'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    ConditionAmount : Decimal(16, 3);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Document Currency'
    @sap.quickinfo : 'SD Document Currency'
    @sap.semantics : 'currency-code'
    TransactionCurrency : String(5);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Inactive Condition'
    @sap.quickinfo : 'Condition is Inactive'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    ConditionInactiveReason : String(1);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Condition Class'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    ConditionClass : String(1);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Scale Basis'
    @sap.quickinfo : 'Scale Basis Indicator'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    PricingScaleBasis : String(3);
    @sap.label : 'Scale Base Val.'
    @sap.quickinfo : 'Scale Base Value'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    ConditionScaleBasisValue : Decimal(24, 9);
    @sap.label : 'Changed Manually'
    @sap.quickinfo : 'Condition Changed Manually'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    ConditionIsManuallyChanged : Boolean;
    to_SalesOrder : Association to A_SalesOrderSimulation {  };
  };

  @cds.external : true
  @cds.persistence.skip : true
  @sap.creatable : 'false'
  @sap.updatable : 'false'
  @sap.deletable : 'false'
  @sap.content.version : '1'
  @sap.label : 'Sales Order Pricing Simulation (API)'
  entity A_SalesOrderPricingSimulation {
    @sap.display.format : 'UpperCase'
    @sap.label : 'Sales Order'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    key SalesOrder : String(10) not null;
    @sap.unit : 'TransactionCurrency'
    @sap.label : 'Net Value'
    @sap.quickinfo : 'Net Value of the Sales Document in Document Currency'
    TotalNetAmount : Decimal(16, 3);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Document Currency'
    @sap.quickinfo : 'SD Document Currency'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    @sap.semantics : 'currency-code'
    TransactionCurrency : String(5);
    to_SalesOrder : Association to A_SalesOrderSimulation {  };
  };

  @cds.external : true
  @cds.persistence.skip : true
  @sap.creatable : 'false'
  @sap.updatable : 'false'
  @sap.deletable : 'false'
  @sap.content.version : '1'
  @sap.label : 'Sales Order Schedule Line Sim (API)'
  entity A_SalesOrderScheduleLineSimln {
    @sap.display.format : 'UpperCase'
    @sap.label : 'Sales Order'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    key SalesOrder : String(10) not null;
    @sap.display.format : 'NonNegative'
    @sap.label : 'Item'
    @sap.quickinfo : 'Sales Order Item'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    key SalesOrderItem : String(6) not null;
    @sap.display.format : 'NonNegative'
    @sap.label : 'Schedule Line Number'
    key ScheduleLine : String(4) not null;
    @sap.display.format : 'Date'
    @sap.label : 'Delivery Date'
    @sap.quickinfo : 'Requested Delivery Date'
    RequestedDeliveryDate : Date;
    @sap.display.format : 'Date'
    @sap.label : 'Delivery Date'
    @sap.quickinfo : 'Confirmed Delivery Date'
    ConfirmedDeliveryDate : Date;
    @sap.label : 'Sales Unit'
    @sap.semantics : 'unit-of-measure'
    OrderQuantityUnit : String(3);
    @sap.label : 'SAP Order Quantity'
    @sap.quickinfo : 'SAP Unit Code for Order Quantity'
    @sap.semantics : 'unit-of-measure'
    OrderQuantitySAPUnit : String(3);
    @sap.display.format : 'UpperCase'
    @sap.label : 'ISO Order Quantity'
    @sap.quickinfo : 'ISO Unit Code for Order Quantity'
    OrderQuantityISOUnit : String(3);
    @sap.unit : 'OrderQuantitySAPUnit'
    @sap.label : 'Order Quantity'
    @sap.quickinfo : 'Order Quantity in Sales Units'
    ScheduleLineOrderQuantity : Decimal(13, 3);
    @sap.unit : 'OrderQuantitySAPUnit'
    @sap.label : 'Confirmed Quantity'
    ConfdOrderQtyByMatlAvailCheck : Decimal(13, 3);
    @sap.unit : 'OrderQuantitySAPUnit'
    @sap.label : 'Open Quantity'
    @sap.quickinfo : 'Open Confirmed Delivery Quantity'
    OpenConfdDelivQtyInOrdQtyUnit : Decimal(13, 3);
    @sap.unit : 'OrderQuantitySAPUnit'
    @sap.label : 'Corr.qty'
    @sap.quickinfo : 'Corrected quantity in sales unit'
    CorrectedQtyInOrderQtyUnit : Decimal(13, 3);
    to_SalesOrder : Association to A_SalesOrderSimulation {  };
    to_SalesOrderItem : Association to A_SalesOrderItemSimulation {  };
  };

  @cds.external : true
  @cds.persistence.skip : true
  @sap.updatable : 'false'
  @sap.deletable : 'false'
  @sap.content.version : '1'
  @sap.label : 'Sales Order Simulation'
  entity A_SalesOrderSimulation {
    @sap.display.format : 'UpperCase'
    @sap.label : 'Sales Order'
    key SalesOrder : String(10) not null;
    @sap.display.format : 'UpperCase'
    @sap.label : 'Sales Order Type'
    SalesOrderType : String(4);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Sales Organization'
    SalesOrganization : String(4);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Distribution Channel'
    DistributionChannel : String(2);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Division'
    OrganizationDivision : String(2);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Sales Group'
    SalesGroup : String(3);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Sales Office'
    SalesOffice : String(4);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Sales District'
    SalesDistrict : String(6);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Sold-to Party'
    SoldToParty : String(10);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Customer Group'
    CustomerGroup : String(2);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Customer Group 1'
    AdditionalCustomerGroup1 : String(3);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Customer Group 2'
    AdditionalCustomerGroup2 : String(3);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Customer Group 3'
    AdditionalCustomerGroup3 : String(3);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Customer Group 4'
    AdditionalCustomerGroup4 : String(3);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Customer Group 5'
    AdditionalCustomerGroup5 : String(3);
    @sap.label : 'Customer Reference'
    PurchaseOrderByCustomer : String(35);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Purchase Order Type'
    @sap.quickinfo : 'Customer Purchase Order Type'
    CustomerPurchaseOrderType : String(4);
    @sap.display.format : 'Date'
    @sap.label : 'Customer Reference Date'
    CustomerPurchaseOrderDate : Date;
    @sap.display.format : 'Date'
    @sap.label : 'Document Date'
    @sap.quickinfo : 'Document Date (Date Received/Sent)'
    SalesOrderDate : Date;
    @sap.display.format : 'UpperCase'
    @sap.label : 'Document Currency'
    @sap.quickinfo : 'SD Document Currency'
    @sap.semantics : 'currency-code'
    TransactionCurrency : String(5);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Reference'
    @sap.quickinfo : 'Reference Document Number'
    AccountingDocExternalReference : String(16);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Alt.Tax Classific.'
    @sap.quickinfo : 'Alternative Tax Classification'
    CustomerTaxClassification1 : String(1);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Tax Class.2 Customer'
    @sap.quickinfo : 'Tax Classification 2 for Customer'
    CustomerTaxClassification2 : String(1);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Tax Class.3 Customer'
    @sap.quickinfo : 'Tax Classification 3 for Customer'
    CustomerTaxClassification3 : String(1);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Tax Class.4 Customer'
    @sap.quickinfo : 'Tax Classification 4 for Customer'
    CustomerTaxClassification4 : String(1);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Tax Class.5 Customer'
    @sap.quickinfo : 'Tax Classification 5 for Customer'
    CustomerTaxClassification5 : String(1);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Tax Class.6 Customer'
    @sap.quickinfo : 'Tax Classification 6 for Customer'
    CustomerTaxClassification6 : String(1);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Tax Class.7 Customer'
    @sap.quickinfo : 'Tax Classification 7 for Customer'
    CustomerTaxClassification7 : String(1);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Tax Class.8 Customer'
    @sap.quickinfo : 'Tax Classification 8 for Customer'
    CustomerTaxClassification8 : String(1);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Tax Class.9 Customer'
    @sap.quickinfo : 'Tax Classification 9 for Customer'
    CustomerTaxClassification9 : String(1);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Tax Departure Country/Region'
    TaxDepartureCountry : String(3);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Tax Destination Country/Region'
    VATRegistrationCountry : String(3);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Price List Type'
    PriceListType : String(2);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Customer Price Group'
    CustomerPriceGroup : String(2);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Order Reason'
    @sap.quickinfo : 'Order Reason (Reason for the Business Transaction)'
    SDDocumentReason : String(3);
    @sap.display.format : 'Date'
    @sap.label : 'Pricing Date'
    @sap.quickinfo : 'Date for Pricing and Exchange Rate'
    PricingDate : Date;
    @sap.display.format : 'UpperCase'
    @sap.label : 'Pricing Procedure'
    @sap.quickinfo : 'Pricing Procedure in Pricing'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    SDPricingProcedure : String(6);
    @sap.display.format : 'Date'
    @sap.label : 'Requested Delivery Date'
    RequestedDeliveryDate : Date;
    @sap.display.format : 'UpperCase'
    @sap.label : 'Shipping Conditions'
    ShippingCondition : String(2);
    @sap.label : 'Complete Delivery'
    @sap.quickinfo : 'Complete Delivery Defined for Each Sales Order'
    CompleteDeliveryIsDefined : Boolean;
    @sap.display.format : 'UpperCase'
    @sap.label : 'Shipping Type'
    ShippingType : String(2);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Incoterms'
    @sap.quickinfo : 'Incoterms (Part 1)'
    IncotermsClassification : String(3);
    @sap.label : 'Incoterms (Part 2)'
    IncotermsTransferLocation : String(28);
    @sap.label : 'Incoterms Location 1'
    IncotermsLocation1 : String(70);
    @sap.label : 'Incoterms Location 2'
    IncotermsLocation2 : String(70);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Incoterms Version'
    IncotermsVersion : String(4);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Reference Document'
    @sap.quickinfo : 'Document Number of Reference Document'
    ReferenceSDDocument : String(10);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Terms of Payment'
    @sap.quickinfo : 'Key for Terms of Payment'
    CustomerPaymentTerms : String(4);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Payment Method'
    PaymentMethod : String(1);
    to_Credit : Association to A_SalesOrderCreditSimulation {  };
    to_Item : Association to many A_SalesOrderItemSimulation {  };
    to_Partner : Association to many A_SalesOrderPartnerSimulation {  };
    to_Pricing : Association to A_SalesOrderPricingSimulation {  };
    to_PricingElement : Association to many A_SalesOrderPrcgElmntSimln {  };
  };

  @cds.external : true
  @cds.persistence.skip : true
  @sap.content.version : '1'
  @sap.label : 'Value Added Service for SO Simulation'
  entity A_SlsOrdSimlnValAddedSrvc {
    @sap.display.format : 'NonNegative'
    @sap.label : 'VAS Service Types'
    key ValueAddedServiceType : String(2) not null;
    @sap.display.format : 'UpperCase'
    @sap.label : 'VAS Sub Services'
    key ValueAddedSubServiceType : String(5) not null;
    @sap.display.format : 'UpperCase'
    @sap.label : 'Reference Document'
    @sap.quickinfo : 'Document Number of Reference Document'
    key SalesOrder : String(10) not null;
    @sap.display.format : 'NonNegative'
    @sap.label : 'Reference Item'
    @sap.quickinfo : 'Item Number of the Reference Item'
    key SalesOrderItem : String(6) not null;
    @sap.display.format : 'UpperCase'
    @sap.label : 'Transaction Number'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    ValAddedSrvcTransactionNumber : String(10);
    @sap.display.format : 'NonNegative'
    @sap.label : 'Item Group'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    ValAddedSrvcItemGroup : String(5);
    @sap.display.format : 'NonNegative'
    @sap.label : 'Item Number'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    ValAddedSrvcItemNumber : String(5);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Material Number'
    @sap.quickinfo : 'Supplementary Product'
    ValueAddedServiceProduct : String(40);
    @sap.label : 'Req Relevance'
    @sap.quickinfo : 'Requirement Relevancy Flag for VAS Material'
    ValAddedSrvcHasToBeOrdered : Boolean;
    @sap.display.format : 'NonNegative'
    @sap.label : 'Increment'
    @sap.quickinfo : 'Order Quantity Multiplier'
    ValAddedSrvcIncrement : String(4);
    @sap.display.format : 'UpperCase'
    @sap.label : 'VAS Charge Code'
    ValueAddedServiceChargeCode : String(3);
    @sap.display.format : 'UpperCase'
    @sap.label : 'Manual Entry Ind.'
    @sap.quickinfo : 'Manual Entry Indicator'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    ValAddedSrvcIsCreatedManually : String(1);
    @sap.display.format : 'NonNegative'
    @sap.label : 'VAS Item Number'
    @sap.quickinfo : 'VAS Item Number in SD'
    @sap.creatable : 'false'
    @sap.updatable : 'false'
    ValAddedSrvcItemNumberInSD : String(6);
    @sap.label : 'Procurmnt Relev'
    @sap.quickinfo : 'Procurement Relevant for VAS Material'
    ValAddedSrvcIsRlvtForProcmt : Boolean;
    @sap.label : 'Field1'
    @sap.quickinfo : 'VAS Field 1 for Free Use by Customer'
    ValueAddedServiceText1 : String(20);
    @sap.label : 'Field2'
    @sap.quickinfo : 'VAS Field 2 for Free Use by Customer'
    ValueAddedServiceText2 : String(20);
    @sap.label : 'Field3'
    @sap.quickinfo : 'VAS Field 3 for Free Use by Customer'
    ValueAddedServiceText3 : String(20);
    @sap.sortable : 'false'
    @sap.filterable : 'false'
    ValueAddedServiceLongText : String(132);
  };
};

