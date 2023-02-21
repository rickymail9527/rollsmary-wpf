using RollsMary.Queue.DataContext;
using System;
using System.Xml;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessBTM(object data) {
            var _apiLog = data as GetApiLogQueueResult;
            string __res = string.Empty;
            //foreach (var _apiLog in list) {
            try {
                __res = PostDataToRESTSimple(_apiLog.wQueryStr, _apiLog.wPostData + (string.IsNullOrEmpty(_apiLog.wPostData) ? "" : "&fromRollexSVC=1&" + "actionDatetime=" + _apiLog.wCurDateTime.Value.ToString("yyyy-MM-dd HH:mm:ss")));
                _apiLog.wResponse = __res;

                XmlDocument _xml = new XmlDocument();
                try {
                    _xml.LoadXml(__res);
                }
                catch {
                    _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                    _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                }

                if (_xml != new XmlDocument()) {
                    if (_xml.GetElementsByTagName("ResponseCode").Count == 1) {
                        if (_xml.GetElementsByTagName("ResponseCode").Item(0).InnerText.Equals("1")) {
                            _apiLog.wStatus = "C";
                        }
                    }

                    if (_apiLog.wStatus != "C") {
                        _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                        _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                    }
                }

                _apiLog.wResponse = __res;
                _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
            }
            catch (Exception ex) {
                _apiLog.wFailCnt = _apiLog.wFailCnt + 1;

                _apiLog.wResponse = (string.IsNullOrEmpty(__res) ? "" : __res + Environment.NewLine + Environment.NewLine) +
                    ex.Message + Environment.NewLine + Environment.NewLine +
                    (ex.InnerException == null ? "" : ex.InnerException.ToString()) + Environment.NewLine + Environment.NewLine +
                    ex.StackTrace;

                //WriteEventLog("Enhandled Exception: [" + _apiLog.wApiName + "]" + _apiLog.wResponse);
            }

            __info.UpdateApiLog(_apiLog);
            //}

        }
    }
}
