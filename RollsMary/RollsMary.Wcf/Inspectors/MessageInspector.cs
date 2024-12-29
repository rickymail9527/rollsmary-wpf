using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.ServiceModel;
using System.ServiceModel.Channels;
using System.ServiceModel.Dispatcher;
using System.Threading.Tasks;
using System.Web;
using NLog;
using RollsMary.Wcf.ExtendProcess;

namespace RollsMary.Wcf.Inspectors {
    public class MessageInspector : IDispatchMessageInspector {
        private readonly ILogger _log = LogManager.GetLogger("requestLogger");
        public object AfterReceiveRequest(ref Message request, IClientChannel channel, InstanceContext instanceContext) {
            LogEventInfo theEvent = new LogEventInfo(LogLevel.Trace, "", "");
            theEvent.Properties["operationName"] = "MessageInspactor-ReceiveRequest";
            theEvent.Properties["action"] = request.Headers.Action.ToString();
            theEvent.Properties["currentURI"] = OperationContext.Current.RequestContext.RequestMessage.Headers.To;
            _log.Log(theEvent);
            InitSlowdownProcess(request.Headers.Action.ToString()).ConfigureAwait(false);
            return DateTime.Now;
        }

        public void BeforeSendReply(ref Message reply, object correlationState) {
            DateTime requestTime = (DateTime)correlationState;
            var duration = DateTime.Now - requestTime;
            LogEventInfo theEvent = new LogEventInfo(LogLevel.Trace, "", "");
            theEvent.Properties["operationName"] = "MessageInspactor-SendReply";
            theEvent.Properties["duration"] = duration;
            _log.Log(theEvent);
        }

        private async Task InitSlowdownProcess(string requestURI) {
            //var appSettings = ConfigurationManager.AppSettings;
            //var connectionStrings = ConfigurationManager.ConnectionStrings;
            ISlowdownProcess process = new SlowdownProcess();
            await process.ProcessAsync(requestURI);
        }
    }
}
