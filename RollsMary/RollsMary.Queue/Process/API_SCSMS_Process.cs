using RollsMary.Queue.DataContext;
using RollsMary.Queue.Helper;
using System;
using System.Linq;
using System.Xml;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessSMS_SC(object data) {
            var _apiLog = data as GetApiLogQueueResult;
            string __res = string.Empty;
            //foreach (var _apiLog in list) {
            try {
                //__res = PostDataToRESTSimpleRAW(_apiLog.wQueryStr, _apiLog.wPostData);
                __res = PostDataToRESTSimple(_apiLog.wQueryStr, _apiLog.wPostData, false, "", null, QueueType.SMS_SC);


                _apiLog.wResponse = __res;
                XmlDocument _xml = new XmlDocument();
                try {
                    //_xml.LoadXml(__res);
                    _xml = JsonToXML(__res);

                } catch {
                    _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                    _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                }
                var _smsDtl = __info.GetSMSDtl(_apiLog.wReferRID).FirstOrDefault();
                if (_xml != new XmlDocument()) {
                    //這裡用status_code的原因看文檔： http://apidoc.qiji.tech
                    if (_xml.GetElementsByTagName("message").Count == 1) {
                        string _msg = _xml.GetElementsByTagName("message").Item(0).InnerText;
                        if (_msg.Equals("success") || _msg.Equals("duplicate ref_id")) {
                            _apiLog.wStatus = "C";

                            if (_smsDtl != null) {
                                _smsDtl.wStatus = "C1";
                                _smsDtl.wTranID = _xml.GetElementsByTagName("sms_id").Item(0).InnerText;
                                __info.SetSMSDtl(_smsDtl.RowID, _smsDtl.wTranID, _smsDtl.wStatus);
                                //pDb.SaveChanges();
                            }
                        }
                    }

                    if (_apiLog.wStatus != "C") {
                        _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                        _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                    }
                }

                _apiLog.wResponse = __res;
                _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
            } catch (Exception ex) {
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
