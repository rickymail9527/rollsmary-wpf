using CRM.Data.Infos.Log;
using Newtonsoft.Json;
using NLog;
using System;
using System.Collections.Generic;
using System.Linq;
using System.ServiceModel.Dispatcher;
using System.Threading;

namespace CRM.Wcf.Inspectors {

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
            //if (correlationState is DateTime) {
            //    DateTime _startCall = (DateTime)correlationState;
            //    TimeSpan _operationDuration = _endCall.Subtract(_startCall);

            //    if (_operationDuration != null)
            //        theEvent.Properties["timeSpent"] = DateTime.Today.Add(_operationDuration).ToString("HH:mm:ss.fff");
            //}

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
            LogInfo _info = new LogInfo();

            string _moduleName = "";
            if (returnValue != null) {
                List<string> _returnValueList = new List<string>();
                if (returnValue.GetType() != null && returnValue.GetType().FullName != null)
                    _returnValueList = returnValue.GetType().FullName.Split('.').ToList();

                if (_returnValueList.Count == 5) {
                    _moduleName = _returnValueList[3];
                }
            }



            new Thread(() => {
                _info.WriteRequestLog(
                    "CRM",
                    Environment.MachineName,
                     __threadID,
                     "RESPONSE",
                     _moduleName,
                     operationName,
                     (returnValue != null) ? theEvent.Properties["queryParms"].ToString() : "",
                     (returnValue != null) ? long.Parse(theEvent.Properties["length"].ToString()) : 0,
                     correlationState is DateTime ? TimeSpan.Parse(theEvent.Properties["timeSpent"].ToString()) : new TimeSpan(),
                     objFromBeforeCall.wTraceID,
                     objFromBeforeCall.wIP,
                     objFromBeforeCall.wClientRtDt
                );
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

            string _moduleName = "";
            if (inputs != null && inputs.Length > 0) {
                List<string> _inputList = new List<string>();

                if (inputs[0].GetType() != null && inputs[0].GetType().FullName != null)
                    _inputList = inputs[0].GetType().FullName.Split('.').ToList();

                if (_inputList.Count == 5) {
                    _moduleName = _inputList[3];
                }
            }

            clsForJSONDeserialize _requestCommonObj = new clsForJSONDeserialize();
            try {
                _requestCommonObj = JsonConvert.DeserializeObject<clsForJSONDeserialize>(JsonConvert.SerializeObject(inputs[0]));
            } catch (Exception) {
                _requestCommonObj.bClientRtDt = new DateTime(1, 1, 1);
                _requestCommonObj.bIp = "";
                _requestCommonObj.bTraceID = "";
            }

            LogInfo _info = new LogInfo();
            new Thread(() => {
                _info.WriteRequestLog(
                    "CRM",
                    Environment.MachineName,
                     __threadID,
                    "REQUEST",
                     _moduleName,
                     operationName,
                    (inputs != null && inputs.Length > 0) ? JsonConvert.SerializeObject(inputs[0]) : "",
                    (inputs != null && inputs.Length > 0) ? long.Parse(theEvent.Properties["length"].ToString()) : 0,
                    new TimeSpan(),
                    _requestCommonObj?.bTraceID,
                    _requestCommonObj?.bIp,
                    _requestCommonObj?.bClientRtDt ?? new DateTime(1, 1, 1)

                    );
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

        private static string GetCallInputParameters(string operationName, Object[] objects) {
            String[] inputs = new string[objects.Length];
            for (int i = 0; i < objects.Length; i++) {
                inputs[i] = (objects[i] == null ? "Null" : objects[i].ToString());
            }
            return String.Format
                ("Input for operation '{0}': '{1}'",
                operationName,
                String.Join(", ", inputs));
        }


    }
}
