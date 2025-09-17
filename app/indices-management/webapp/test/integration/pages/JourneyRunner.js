sap.ui.define([
    "sap/fe/test/JourneyRunner",
	"indicesmanagement/test/integration/pages/IndicesList",
	"indicesmanagement/test/integration/pages/IndicesObjectPage"
], function (JourneyRunner, IndicesList, IndicesObjectPage) {
    'use strict';

    var runner = new JourneyRunner({
        launchUrl: sap.ui.require.toUrl('indicesmanagement') + '/test/flpSandbox.html#indicesmanagement-tile',
        pages: {
			onTheIndicesList: IndicesList,
			onTheIndicesObjectPage: IndicesObjectPage
        },
        async: true
    });

    return runner;
});

