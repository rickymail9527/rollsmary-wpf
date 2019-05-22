using RollsMary.Queue.DataContext;
using RollsMary.Queue.Helper;
using RollsMary.Share.Global.Constants;
using System;
using System.Xml;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessRestApi(object data) {
            GetApiLogQueueResult _apiLog = data as GetApiLogQueueResult;
            string __res = string.Empty;
            __res = PostDataToRESTSimple(_apiLog.wQueryStr, _apiLog.wPostData + (string.IsNullOrEmpty(_apiLog.wPostData) ? "" : "&fromRollexSVC=1&" + "actionDatetime=" + _apiLog.wCurDateTime.Value.ToString(ConstantString.STR_DATETIME)));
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
                if (_apiLog.wApiName.StartsWith("v") || _apiLog.wApiName.StartsWith("UO")) {
                    if (_xml.GetElementsByTagName("ResponseCode").Count == 1) {
                        if (_xml.GetElementsByTagName("ResponseCode").Item(0).InnerText.Equals("0")) {
                            _apiLog.wStatus = "C";
                            QueueInfo.AddApiLogDone(_apiLog.RowID, __res);
                        }
                    }

                    if (_apiLog.wStatus != "C") {
                        _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                        _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                    }
                }
                else {
                    if (_xml.GetElementsByTagName("ResponseCode").Count == 1) {
                        if (_xml.GetElementsByTagName("ResponseCode").Item(0).InnerText.Equals("1")) {
                            _apiLog.wStatus = "C";
                            QueueInfo.AddApiLogDone(_apiLog.RowID, __res);
                        }
                    }

                    if (_apiLog.wStatus != "C") {
                        _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                        _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                    }
                }
            }//end _xml != new XmlDocument()

            _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
            __info.UpdateApiLog(_apiLog);

        }
    }
}
