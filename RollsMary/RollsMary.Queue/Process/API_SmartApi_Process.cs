using RollsMary.Queue.DataContext;
using RollsMary.Queue.Helper;
using System;
using System.Xml;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessSmartApi(object data) {
            GetApiLogQueueResult _apiLog = data as GetApiLogQueueResult;
            string __res = String.Empty;
            try {
                if (_apiLog.wApiName.StartsWith(ENUM_API_NAME.SMART_API.ToString())) {
                    if (!_apiLog.wPostData.Contains("&httpMethod=")) {
                        _apiLog.wPostData = (_apiLog.wPostData ?? "") + "&httpMethod=" + (_apiLog.wApiName.Contains("_vIns") ? "POST" : _apiLog.wApiName.Contains("_vUpd") ? "PUT" : "DELETE");
                    }
                }
                QueueUtil.CallSmartApiTime++;

                //LogUtil.Log(LogType.Debug, _apiLog, "DS1.SmartApi Ready to PostData" + QueueUtil.GetSmartApiPostInfo());    // marco remark at 20170202 
                string _extPostLogDS2Msg = string.Format("DS2.SmartApi wReferRID={0},wFailCnt={1},RowID={2},", _apiLog.wReferRID, _apiLog.wFailCnt, _apiLog.RowID);
                __res = PostDataToRESTSimple(_apiLog.wQueryStr, _apiLog.wPostData + (string.IsNullOrEmpty(_apiLog.wPostData) ? "" : "&fromRollexSVC=1&" + "actionDatetime=" + _apiLog.wCurDateTime.Value.ToString("yyyy-MM-dd HH:mm:ss")) + "&TempCallSmartApiCnt=" + QueueUtil.CallSmartApiTime.ToString(), true, _extPostLogDS2Msg, _apiLog);
                //LogUtil.Log(LogType.Debug, _apiLog, "DS3.SmartApi Result for PostData " + QueueUtil.GetSmartApiPostInfo() + __res ?? "");   // marco remark at 20170202 
                _apiLog.wResponse = __res;

                XmlDocument _xml = new XmlDocument();
                try {
                    _xml.LoadXml(__res);
                } catch {
                    _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                    _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                }

                if (_xml != new XmlDocument()) {
                    if (_apiLog.wApiName.StartsWith(ENUM_API_NAME.SMART_API.ToString())) {
                        if (_xml.GetElementsByTagName("status").Count == 1) {
                            if (_xml.GetElementsByTagName("status").Item(0).InnerText.Equals("200")) {
                                _apiLog.wStatus = "C";
                            }
                        }

                        if (_apiLog.wStatus != "C") {
                            _apiLog.wFailCnt += 1;
                        }

                        _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                    } else {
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
                }

                _apiLog.wResponse = __res;
                _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                //LogUtil.Log(LogType.Debug, _apiLog, "DS4.SmartApi Response" + QueueUtil.GetSmartApiPostInfo());     // marco remark at 20170202 
            } catch (Exception ex) {
                LogUtil.Log(LogType.Debug, _apiLog, "DS4E.SmartApi Error Call" + QueueUtil.GetSmartApiPostInfo());
                _apiLog.wFailCnt = _apiLog.wFailCnt + 1;

                _apiLog.wResponse = (string.IsNullOrEmpty(__res) ? "" : __res + Environment.NewLine + Environment.NewLine) +
                    ex.Message + Environment.NewLine + Environment.NewLine +
                    (ex.InnerException == null ? "" : ex.InnerException.ToString()) + Environment.NewLine + Environment.NewLine +
                    ex.StackTrace;

                //WriteEventLog("Enhandled Exception: [" + _apiLog.wApiName + "]" + _apiLog.wResponse);
            }

            __info.UpdateApiLog(_apiLog, "DS5.SmartApi UpdateDb" + QueueUtil.GetSmartApiPostInfo());


        }
    }
}
