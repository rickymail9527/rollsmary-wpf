using System;
using Newtonsoft.Json;
using NLog;
using System.Collections.Specialized;
using System.Web;

namespace RollsMary.Share.Helper {
    public class WebApiLogUtil {
        private const int MAX_LENGTH = 5000;

        public object LogApi(string apiName, DateTime startCallDate, object inputValue, object returnValue, object errorException = null) {
            //Mainly information required to log - datetime - api call - Input param - duration - length or request & response - host - client IP
            try {
                //Logger _log = LogManager.GetCurrentClassLogger();
                Logger _log = LogManager.GetLogger("WebApi");
                LogEventInfo theEvent = new LogEventInfo(LogLevel.Trace, "", "");
                string fileName = HttpContext.Current.Request.FilePath;
                theEvent.Properties["fileName"] = fileName;
                theEvent.Properties["apiName"] = apiName;
                theEvent.Properties["type"] = "REQUEST";
                theEvent.Properties["IP"] = GetIP();
                //Input
                if (inputValue != null) {
                    string _inputData = string.Empty;
                    if (inputValue is NameValueCollection) {
                        NameValueCollection _vc = (NameValueCollection)inputValue;
                        foreach (string _key in _vc) {
                            _inputData += string.Format("{0}={1}&", _key, _vc.GetValues(_key)[0]);
                        }
                    } else {
                        _inputData = JsonConvert.SerializeObject(inputValue);
                    }
                    theEvent.Properties["InputLength"] = _inputData.Length;
                    theEvent.Properties["queryParms"] = _inputData.Length > MAX_LENGTH ? _inputData.Substring(0, MAX_LENGTH) : _inputData;

                }
                //return
                if (returnValue != null) {
                    string _str = JsonConvert.SerializeObject(returnValue);
                    theEvent.Properties["ReturnLength"] = _str.Length;
                    theEvent.Properties["ReturnValue"] = _str.Length > MAX_LENGTH ? _str.Substring(0, MAX_LENGTH) : _str;
                }

                //Error
                if (errorException!=null) {
                    string _errStr = string.Empty;
                    if (errorException is Exception) {
                        Exception _ex = (Exception)errorException;
                        _errStr =  "[Err]" + _ex.Message + "\r\n" + _ex.StackTrace + "\r\n";
                    } else {
                        _errStr = JsonConvert.SerializeObject(errorException);
                    }
                    theEvent.Properties["ExceptionLength"] = _errStr.Length;
                    theEvent.Properties["ExceptionValue"] = _errStr.Length > MAX_LENGTH ? _errStr.Substring(0, MAX_LENGTH) : _errStr;
                }

                //duration
                DateTime _endCall = DateTime.Now;
                TimeSpan _operationDuration = _endCall.Subtract(startCallDate);

                if (_operationDuration != null) {
                    theEvent.Properties["timeSpent"] = DateTime.Today.Add(_operationDuration).ToString("HH:mm:ss.fff");
                }
                _log.Log(theEvent);
                _log.Debug("demo");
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
