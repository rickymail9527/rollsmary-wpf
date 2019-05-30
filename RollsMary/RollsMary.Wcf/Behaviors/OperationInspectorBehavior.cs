using RollsMary.Wcf.Inspectors;
using System;
using System.ServiceModel.Description;

namespace RollsMary.Wcf.Behaviors {

    public class OperationInspectorBehavior : Attribute, IOperationBehavior {

        public void AddBindingParameters(OperationDescription operationDescription, System.ServiceModel.Channels.BindingParameterCollection bindingParameters) {
        }

        public void ApplyClientBehavior(OperationDescription operationDescription, System.ServiceModel.Dispatcher.ClientOperation clientOperation) {
        }

        public void ApplyDispatchBehavior(OperationDescription operationDescription, System.ServiceModel.Dispatcher.DispatchOperation dispatchOperation) {
            if (System.Configuration.ConfigurationManager.AppSettings["LogRequest"] is string && System.Configuration.ConfigurationManager.AppSettings["LogRequest"] == "false")
                return;

            dispatchOperation.ParameterInspectors.Add(new OperationInspector());
        }

        public void Validate(OperationDescription operationDescription) {
        }
    }
}