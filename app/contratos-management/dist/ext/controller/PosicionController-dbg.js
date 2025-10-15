sap.ui.define([
    "sap/m/MessageToast",
    "sap/m/MessageBox"
], function(MessageToast, MessageBox) {
    'use strict';

    return {
        recalcularPosicion: function(oContext, aSelectedContexts) {
            
            if (!oContext) {
                MessageBox.error("No se pudo encontrar el contexto de la posición actual.");
                return;
            }

            const oModel = oContext.getModel();
            const sPosicionId = oContext.getProperty("ID");

            if (!sPosicionId) {
                MessageBox.error("No se pudo obtener el ID de la posición desde el contexto.");
                return;
            }

            // 1. Crear un "binding" a la acción que quieres ejecutar.
            // El path es el nombre de la acción con una barra al inicio.
            const oActionBinding = oModel.bindContext("/recalcularPosicion(...)");

            // 2. Establecer los parámetros requeridos por la acción.
            // El primer argumento es el nombre del parámetro en tu CDS ("posicionId").
            // El segundo es el valor que obtuviste del contexto.
            oActionBinding.setParameter("posicionId", sPosicionId);
            
            MessageToast.show(`Enviando a recalcular la posición ID: ${sPosicionId}`);

            // 3. Ejecutar la acción. Esto devuelve una Promesa (Promise).
            oActionBinding.execute()
                .then(() => {
                    // 4. Manejar el ÉXITO de la promesa
                    MessageBox.success(`La posición ${sPosicionId} fue recalculada correctamente.`);
                    
                    // En V4, a menudo los datos se refrescan automáticamente.
                    // Si no es el caso, puedes refrescar el contexto actual.
                    oContext.refresh();
                })
                .catch((oError) => {
                    // 5. Manejar el ERROR de la promesa
                    const sErrorMsg = oError.message || "Ocurrió un error desconocido.";
                    MessageBox.error(`Error al recalcular la posición ${sPosicionId}: \n${sErrorMsg}`);
                });
        }
    };
});