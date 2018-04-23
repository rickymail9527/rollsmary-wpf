using Newtonsoft.Json;
using NLog;
using RollsMary.Data.Infos.Base;
using System;
using System.ServiceModel.Dispatcher;
using System.Threading;

namespace RollsMary.Wcf.Inspectors {

    public class OperationInspector : IParameterInspector {

        private class clsForJSONDeserialize {
            public string bTraceID { get; set; }
            public string bIp { get; set; }
            public DateTime bClientRtDt { get; set; }
        }

        private class BeforeCallReturnObjectClass {
            public DateTime wStartCall { get; set; }
            public string wTraceID { get; set; }
            public string wIP { get; set; }
            public DateTime wClientRtDt { get; set; }
        }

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
            BeforeCallReturnObjectClass objFromBeforeCall = (BeforeCallReturnObjectClass)correlationState;

            if (objFromBeforeCall.wStartCall != null) {
                DateTime _startCall = (DateTime)objFromBeforeCall.wStartCall;
                TimeSpan _operationDuration = _endCall.Subtract(_startCall);

                if (_operationDuration != null)
                    theEvent.Properties["timeSpent"] = DateTime.Today.Add(_operationDuration).ToString("HH:mm:ss.fff");
                else
                    theEvent.Properties["timeSpent"] = new TimeSpan();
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
                    pTimeSpent = TimeSpan.Parse(theEvent.Properties["timeSpent"].ToString()),
                    pTraceID = objFromBeforeCall.wTraceID,
                    pIP = objFromBeforeCall.wIP,
                    pClientRtDt = objFromBeforeCall.wClientRtDt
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

            clsForJSONDeserialize _requestCommonObj = new clsForJSONDeserialize();
            try {
                _requestCommonObj = JsonConvert.DeserializeObject<clsForJSONDeserialize>(JsonConvert.SerializeObject(inputs[0]));
            } catch (Exception) {
                _requestCommonObj.bClientRtDt = new DateTime(1, 1, 1);
                _requestCommonObj.bIp = "";
                _requestCommonObj.bTraceID = "";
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
                    pTimeSpent = new TimeSpan(),
                    pTraceID = _requestCommonObj?.bTraceID,
                    pIP = _requestCommonObj?.bIp,
                    pClientRtDt = _requestCommonObj?.bClientRtDt ?? new DateTime(1, 1, 1)
                });
            }).Start();

            BeforeCallReturnObjectClass objreturn = new BeforeCallReturnObjectClass();
            objreturn.wStartCall = DateTime.Now;
            if (_requestCommonObj != null) {
                objreturn.wTraceID = _requestCommonObj.bTraceID;
                objreturn.wIP = _requestCommonObj.bIp;
                objreturn.wClientRtDt = _requestCommonObj.bClientRtDt;
            }

            return objreturn;
        }
    }
}