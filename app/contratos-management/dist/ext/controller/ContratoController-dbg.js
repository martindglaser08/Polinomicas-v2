sap.ui.define([
    "sap/m/MessageToast",
    "sap/m/MessageBox"
], function(MessageToast, MessageBox) {
    'use strict';

    return {
        recalcularContrato: function(oContext, aSelectedContexts) {
            
            if (!oContext) {
                MessageBox.error("No se pudo encontrar el contexto del contrato actual.");
                return;
            }

            const oModel = oContext.getModel();
            const sContratoId = oContext.getProperty("ID");

            if (!sContratoId) {
                MessageBox.error("No se pudo obtener el ID del contrato desde el contexto.");
                return;
            }

            // 1. Crear un "binding" a la acción que quieres ejecutar.
            // El path es el nombre de la acción con una barra al inicio.
            const oActionBinding = oModel.bindContext("/recalcularContrato(...)");

            // 2. Establecer los parámetros requeridos por la acción.
            // El primer argumento es el nombre del parámetro en tu CDS ("contratoId").
            // El segundo es el valor que obtuviste del contexto.
            oActionBinding.setParameter("contratoId", sContratoId);
            
            MessageToast.show(`Enviando a recalcular el contrato ID: ${sContratoId}`);

            // 3. Ejecutar la acción. Esto devuelve una Promesa (Promise).
            oActionBinding.execute()
                .then(() => {
                    // 4. Manejar el ÉXITO de la promesa
                    MessageBox.success(`El contrato ${sContratoId} fue recalculado correctamente.`);
                    
                    // En V4, a menudo los datos se refrescan automáticamente.
                    // Si no es el caso, puedes refrescar el contexto actual.
                    oContext.refresh();
                })
                .catch((oError) => {
                    // 5. Manejar el ERROR de la promesa
                    const sErrorMsg = oError.message || "Ocurrió un error desconocido.";
                    MessageBox.error(`Error al recalcular el contrato ${sContratoId}: \n${sErrorMsg}`);
                });
        }
    };
});