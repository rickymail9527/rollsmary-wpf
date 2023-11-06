using Newtonsoft.Json;
using NLog;
using System;
using System.Collections.Specialized;
using System.Web;

namespace RollsMary.Share.Helper {
    public class WebApiLogUtil {
        private const int MAX_LENGTH = 5000;

        public object LogApi(string pType, string pAspName, string pApiName, DateTime pStartCallDate, object pInputValue, object pReturnValue, object pErrorException = null) {
            //Mainly information required to log - datetime - api call - Input param - duration - length or request & response - host - client IP
            try {
                //Logger _log = LogManager.GetCurrentClassLogger();
                Logger _log = LogManager.GetLogger("requestLogger_" + "WebApi");
                if (pType != "") {
                    _log = LogManager.GetLogger("requestLogger_" + pType);
                }
                LogEventInfo theEvent = new LogEventInfo(LogLevel.Trace, "", "");
                string apiPath = HttpContext.Current.Request.FilePath;
                theEvent.Properties["startdatetime"] = pStartCallDate;
                theEvent.Properties["apiPath"] = apiPath;
                theEvent.Properties["aspName"] = pAspName;
                theEvent.Properties["apiName"] = pApiName;
                theEvent.Properties["type"] = "REQUEST";
                theEvent.Properties["IpAddress"] = GetIP();
                //Input
                if (pInputValue != null) {
                    string _inputData = string.Empty;
                    if (pInputValue is NameValueCollection) {
                        NameValueCollection _vc = (NameValueCollection)pInputValue;
                        foreach (string _key in _vc) {
                            _inputData += string.Format("{0}={1}&", _key, _vc.GetValues(_key)[0]);
                        }
                    } else {
                        _inputData = JsonConvert.SerializeObject(pInputValue);
                    }
                    //theEvent.Properties["InputLength"] = _inputData.Length;
                    theEvent.Properties["queryParms"] = _inputData.Length > MAX_LENGTH ? _inputData.Substring(0, MAX_LENGTH) : _inputData;

                }
                //return
                if (pReturnValue != null) {
                    string _str = JsonConvert.SerializeObject(pReturnValue);
                    theEvent.Properties["ReturnLength"] = _str.Length;
                    theEvent.Properties["ReturnValue"] = _str.Length > MAX_LENGTH ? _str.Substring(0, MAX_LENGTH) : _str;
                }

                //Error
                if (pErrorException != null) {
                    string _errStr = string.Empty;
                    if (pErrorException is Exception) {
                        Exception _ex = (Exception)pErrorException;
                        _errStr = "[Err]" + _ex.Message + "\r\n" + _ex.StackTrace + "\r\n";
                    } else {
                        _errStr = JsonConvert.SerializeObject(pErrorException);
                    }
                    //theEvent.Properties["ExceptionLength"] = _errStr.Length;
                    theEvent.Properties["ExceptionValue"] = _errStr.Length > MAX_LENGTH ? _errStr.Substring(0, MAX_LENGTH) : _errStr;
                }

                //duration
                DateTime _endCall = DateTime.Now;
                TimeSpan _operationDuration = _endCall.Subtract(pStartCallDate);

                if (_operationDuration != null) {
                    theEvent.Properties["timeSpent"] = DateTime.Today.Add(_operationDuration).ToString("HH:mm:ss.fff");
                }
                _log.Log(theEvent);
                //_log.Debug("demo");
            } catch { }

            return DateTime.Now;
        }


        public static String GetIP() {
            String ip =
                HttpContext.Current.Request.ServerVariables["HTTP_X_FORWARDED_FOR"];

            if (string.IsNullOrEmpty(ip)) {
                ip = HttpContext.Current.Request.ServerVariables["REMOTE_ADDR"];
            }

            return ip;
        }


    }
}
