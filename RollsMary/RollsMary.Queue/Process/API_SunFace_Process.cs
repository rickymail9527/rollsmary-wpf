using RollsMary.Queue.DataContext;
using RollsMary.Queue.Helper;
using RollsMary.Share.Global.Constants;
using System;
using System.Xml;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessSunFace(object data) {
            GetApiLogQueueResult _apiLog = data as GetApiLogQueueResult;
            string __res = string.Empty;
            __res = PostDataToRESTSimple(_apiLog.wQueryStr, _apiLog.wPostData, false, "", null, QueueType.SUNFACE);
            _apiLog.wResponse = __res;

            XmlDocument _xml = new XmlDocument();
            try {
                _xml = JsonToXML(__res);
            }
            catch {
                _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
            }

            if (_xml != new XmlDocument()) {
                if (_xml.GetElementsByTagName("InnerXML").Count == 1) {
                    if (_xml.GetElementsByTagName("InnerXML").Item(0).FirstChild.InnerText.Equals("true")) {
                        _apiLog.wStatus = "C";
                        QueueInfo.AddApiLogDone(_apiLog.RowID, __res);
                    }
                }

                if (_apiLog.wStatus != "C") {
                    _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                    _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                }
            }//end _xml != new XmlDocument()

            _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
            __info.UpdateApiLog(_apiLog);

        }
    }
}
