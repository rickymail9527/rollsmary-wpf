using Newtonsoft.Json;
using NLog;
using RollsMary.Data.Infos.Base;
using System;
using System.Runtime;
using System.ServiceModel.Dispatcher;
using System.Threading;
using System.Threading.Tasks;

namespace RollsMary.Wcf.Inspectors {

    public class OperationInspector : IParameterInspector {

        private class clsForJSONDeserialize {
            public string bTraceID { get; set; }
            public string bIp { get; set; }
            public DateTime bClientRtDt { get; set; }
            public string bTraceRemark { get; set; }
        }

        private class BeforeCallReturnObjectClass {
            public DateTime wStartCall { get; set; }
            public string wTraceID { get; set; }
            public string wIp { get; set; }
            public DateTime wClientRtDt { get; set; }
            public string wTraceRemark { get; set; }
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

            DateTime _startCall = DateTime.Now;
            DateTime _endCall = DateTime.Now;
            BeforeCallReturnObjectClass objFromBeforeCall = (BeforeCallReturnObjectClass)correlationState;

            if (objFromBeforeCall.wStartCall != null) {
                _startCall = (DateTime)objFromBeforeCall.wStartCall;
                theEvent.Properties["durationMS"] = _endCall.Subtract(_startCall).Milliseconds;
            } else {
                theEvent.Properties["durationMS"] = 0;
            }

            //NLog
            Logger _log = LogManager.GetLogger("requestLogger");
            theEvent.Properties["ip"] = objFromBeforeCall.wIp;
            theEvent.Properties["traceID"] = objFromBeforeCall.wTraceID;
            theEvent.Properties["clientDt"] = objFromBeforeCall.wClientRtDt;
            theEvent.Properties["traceRemark"] = objFromBeforeCall.wTraceRemark;
            _log.Log(theEvent);

            //--Write DB Log
            BaseInfo _info = new BaseInfo();
            new Task(() => {
                _info.WriteRequestLog(new Data.RequestModels.Base.WriteRequestLogRt() {
                    pDBName = "ROLLSMARY",
                    pIISName = System.Environment.MachineName,
                    pThreadID = __threadID,
                    pType = "RESPONSE",
                    pModuleName = string.Empty,
                    pOperateName = operationName,
                    pParams = (returnValue != null) ? theEvent.Properties["queryParms"].ToString() : "",
                    pDataLength = (returnValue != null) ? long.Parse(theEvent.Properties["length"].ToString()) : 0,
                    pTimeSpent = TimeSpan.Parse(DateTime.Today.Add(_endCall.Subtract(_startCall)).ToString("HH:mm:ss.fff")),
                    pTraceID = objFromBeforeCall.wTraceID,
                    pIP = objFromBeforeCall.wIp,
                    pClientRtDt = objFromBeforeCall.wClientRtDt,
                    pTraceRemark = objFromBeforeCall.wTraceRemark
                });
            }).Start();
            //2024-04-23 Osborn add, 針對序列化後的超大物件進行回收
            GCSettings.LargeObjectHeapCompactionMode = GCLargeObjectHeapCompactionMode.CompactOnce;
            GC.Collect();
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
                _requestCommonObj.bTraceRemark = "";
            }

            //NLog
            Logger _log = LogManager.GetLogger("requestLogger");
            theEvent.Properties["ip"] = _requestCommonObj?.bIp;
            theEvent.Properties["traceID"] = _requestCommonObj?.bTraceID;
            theEvent.Properties["clientDt"] = _requestCommonObj?.bClientRtDt;
            theEvent.Properties["traceRemark"] = _requestCommonObj?.bTraceRemark;
            _log.Log(theEvent);

            //--Write DB Log
            string _params = "";

            //Jacky: 因為需要拎 wcflog 做test case, 所以拎走呢三個常變的數據
            try {
                if (inputs != null && inputs.Length > 0) {
                    ((Share.Models.BaseRt)inputs[0]).bTraceID = null;
                    ((Share.Models.BaseRt)inputs[0]).bIp = null;
                    ((Share.Models.BaseRt)inputs[0]).bClientRtDt = null;
                    ((Share.Models.BaseRt)inputs[0]).bTraceRemark = null;
                    _params = JsonConvert.SerializeObject(inputs);
                }
            } catch (Exception) {
                if (inputs != null && inputs.Length > 0) {
                    _params = JsonConvert.SerializeObject(inputs);
                }
            }

            new Task(() => {
                WriteRequestLog(__threadID, "REQUEST", string.Empty, operationName, _params, _params.Length, new TimeSpan(), _requestCommonObj?.bTraceID, _requestCommonObj?.bIp,
                        _requestCommonObj?.bClientRtDt ?? new DateTime(1, 1, 1), _requestCommonObj?.bTraceRemark);
            }).Start();

            BeforeCallReturnObjectClass objreturn = new BeforeCallReturnObjectClass();
            objreturn.wStartCall = DateTime.Now;
            if (_requestCommonObj != null) {
                objreturn.wTraceID = _requestCommonObj.bTraceID;
                objreturn.wIp = _requestCommonObj.bIp;
                objreturn.wClientRtDt = _requestCommonObj.bClientRtDt;
                objreturn.wTraceRemark = _requestCommonObj.bTraceRemark;
            }
            //2024-04-23 Osborn add, 針對序列化後的超大物件進行回收
            GCSettings.LargeObjectHeapCompactionMode = GCLargeObjectHeapCompactionMode.CompactOnce;
            GC.Collect();
            return objreturn;
        }

        private static void WriteRequestLog(int pThreadID, string pType, string pModuleName, string pOperationName, string pParams, Int64 pLen, TimeSpan pTimeSpent, string pTraceID, string pIp, DateTime pClientRtDt, string pTraceRemark) {
            BaseInfo _info = new BaseInfo();
            Data.RequestModels.Base.WriteRequestLogRt _rt = new Data.RequestModels.Base.WriteRequestLogRt() {
                pDBName = "ROLLSMARY",
                pIISName = System.Environment.MachineName,
                pThreadID = pThreadID,
                pType = "REQUEST",
                pModuleName = pModuleName,
                pOperateName = pOperationName,
                pParams = pParams,
                pDataLength = pLen,
                pTimeSpent = new TimeSpan(),
                pTraceID = pTraceID,
                pIP = pIp,
                pClientRtDt = pClientRtDt,
                pTraceRemark = pTraceRemark
            };
            _info.WriteRequestLog(_rt);
        }
    }
}
