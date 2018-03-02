using Newtonsoft.Json;
using NLog;
using RollsMary.Data.Infos.Base;
using System;
using System.ServiceModel.Dispatcher;
using System.Threading;

namespace RollsMary.Wcf.Inspectors {

    public class OperationInspector : IParameterInspector {
        private int __threadID = 0;
        private const int MAX_LENGTH = 2000;

        public void AfterCall(string operationName, object[] outputs, object returnValue, object correlationState) {
            LogEventInfo theEvent = new LogEventInfo(LogLevel.Trace, "", "");
            theEvent.Properties["operationName"] = operationName;
            theEvent.Properties["type"] = "RESPONSE";

            if (returnValue != null) {
                string _str = JsonConvert.SerializeObject(returnValue);
                theEvent.Properties["length"] = _str.Length;
                theEvent.Properties["queryParms"] = _str.Length > MAX_LENGTH ? _str.Substring(0, MAX_LENGTH) : _str;
            }

            DateTime _endCall = DateTime.Now;
            if (correlationState is DateTime) {
                DateTime _startCall = (DateTime)correlationState;
                TimeSpan _operationDuration = _endCall.Subtract(_startCall);

                if (_operationDuration != null)
                    theEvent.Properties["timeSpent"] = DateTime.Today.Add(_operationDuration).ToString("HH:mm:ss.fff");
            }

            //NLog
            //Logger _log = LogManager.GetLogger("requestLogger");
            //_log.Log(theEvent);

            //--Write DB Log
            BaseInfo _info = new BaseInfo();
            new Thread(() => {
                _info.WriteRequestLog(new Data.RequestModels.Base.WriteRequestLogRt() {
                    pDBName = "ROLLSMARY",
                    pIISName = System.Environment.MachineName,
                    pThreadID = __threadID,
                    pType = "RESPONSE",
                    pModuleName = string.Empty,
                    pOperateName = operationName,
                    pParams = (returnValue != null) ? theEvent.Properties["queryParms"].ToString() : "",
                    pDataLength = (returnValue != null) ? long.Parse(theEvent.Properties["length"].ToString()) : 0,
                    pTimeSpent = correlationState is DateTime ? TimeSpan.Parse(theEvent.Properties["timeSpent"].ToString()) : new TimeSpan()
                });
            }).Start();
        }

        public object BeforeCall(string operationName, object[] inputs) {
            __threadID = Thread.CurrentThread.ManagedThreadId;//int.Parse(DateTime.Now.ToString("ffffff"));

            LogEventInfo theEvent = new LogEventInfo(LogLevel.Trace, "", "");
            theEvent.Properties["operationName"] = operationName;
            theEvent.Properties["type"] = "REQUEST";

            if (inputs != null && inputs.Length > 0) {
                string _str = JsonConvert.SerializeObject(inputs);
                theEvent.Properties["length"] = _str.Length;
                theEvent.Properties["queryParms"] = _str.Length > MAX_LENGTH ? _str.Substring(0, MAX_LENGTH) : _str;
            }

            //NLog
            //Logger _log = LogManager.GetLogger("requestLogger");
            //_log.Log(theEvent);

            //--Write DB Log
            BaseInfo _info = new BaseInfo();
            new Thread(() => {
                _info.WriteRequestLog(new Data.RequestModels.Base.WriteRequestLogRt() {
                    pDBName = "ROLLSMARY",
                    pIISName = System.Environment.MachineName,
                    pThreadID = __threadID,
                    pType = "REQUEST",
                    pModuleName = string.Empty,
                    pOperateName = operationName,
                    pParams = (inputs != null && inputs.Length > 0) ? JsonConvert.SerializeObject(inputs) : "",
                    pDataLength = (inputs != null && inputs.Length > 0) ? long.Parse(theEvent.Properties["length"].ToString()) : 0,
                    pTimeSpent = new TimeSpan()
                });
            }).Start();

            return DateTime.Now;
        }
    }
}