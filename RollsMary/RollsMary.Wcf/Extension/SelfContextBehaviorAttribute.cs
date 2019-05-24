using System;
using System.ServiceModel;
using System.ServiceModel.Channels;
using System.ServiceModel.Description;
using System.ServiceModel.Dispatcher;

namespace RollsMary.Wcf.Extension {

    public class SelfContextBehaviorAttribute : Attribute, IServiceBehavior {

        public void AddBindingParameters(ServiceDescription serviceDescription, ServiceHostBase serviceHostBase,
            System.Collections.ObjectModel.Collection<ServiceEndpoint> endpoints, BindingParameterCollection bindingParameters) {
            //no-op
        }

        public void ApplyDispatchBehavior(ServiceDescription serviceDescription, ServiceHostBase serviceHostBase) {
            foreach (ChannelDispatcher cd in serviceHostBase.ChannelDispatchers) {
                foreach (EndpointDispatcher ed in cd.Endpoints) {
                    ed.DispatchRuntime.MessageInspectors.Add(new SelfContextMessageInspector());
                }
            }
        }

        public void Validate(ServiceDescription serviceDescription, System.ServiceModel.ServiceHostBase serviceHostBase) {
            //no-op
        }
    }
}