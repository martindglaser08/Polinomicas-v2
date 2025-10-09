sap.ui.define([
    "sap/m/MessageBox",
    "sap/ui/core/Core"
], function(MessageBox, Core) {
    'use strict';

    return {
        recalcularPosiciones: function(oBindingContext, aSelectedContexts) {
            const oExtensionAPI = this;

            // --- ESTE ES EL CAMBIO CLAVE ---
            // Accedemos a la propiedad _view directamente, como se ve en tu captura.
            const oView = oExtensionAPI._view; 
            
            // Una vez que tenemos la vista, el resto del código funciona igual.
            const oModel = oView.getModel();
            const oActionBinding = oModel.bindContext("/recalcularTodo(...)");

            const onRecalculationComplete = (oResult) => {
                const oSummary = oResult.getObject();
                MessageBox.success(
                    `Recálculo completado:\n` +
                    `- Total: ${oSummary.total}\n` +
                    `- Éxito: ${oSummary.success}\n` +
                    `- Sin cambios: ${oSummary.noChange}\n` +
                    `- Errores: ${oSummary.errors}\n\n` +
                    `Mensaje: ${oSummary.message}`
                );
            };
            
            const onError = (oError) => {
                const sErrorMessage = oError.error ? oError.error.message : oError.message;
                MessageBox.error(sErrorMessage);
            };

            oView.setBusy(true);

            oActionBinding.invoke()
                .then(() => {
                    onRecalculationComplete(oActionBinding.getBoundContext());
                    // El método refresh() sí suele estar en la raíz del ExtensionAPI (this)
                    oExtensionAPI.refresh(); 
                })
                .catch(onError)
                .finally(() => {
                    oView.setBusy(false);
                });
        }
    };
});