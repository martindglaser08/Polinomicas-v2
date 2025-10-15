sap.ui.define([
    "sap/fe/test/JourneyRunner",
	"contratosmanagement/test/integration/pages/ContratosList",
	"contratosmanagement/test/integration/pages/ContratosObjectPage"
], function (JourneyRunner, ContratosList, ContratosObjectPage) {
    'use strict';

    var runner = new JourneyRunner({
        launchUrl: sap.ui.require.toUrl('contratosmanagement') + '/test/flpSandbox.html#contratosmanagement-tile',
        pages: {
			onTheContratosList: ContratosList,
			onTheContratosObjectPage: ContratosObjectPage
        },
        async: true
    });

    return runner;
});

