using Newtonsoft.Json;
using RollsMary.Queue.DataContext;
using RollsMary.Queue.Model;
using System;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessSofitelFxRate(object data) {
            var _apiLog = data as GetApiLogQueueResult;
            string __res = string.Empty;
            //foreach (var _apiLog in list) {
            try {
                __res = PostDataToRESTSimpleRAW(_apiLog.wQueryStr, _apiLog.wPostData);

                _apiLog.wResponse = __res;

                //XmlDocument _xml = new XmlDocument();
                //try {
                //    _xml.LoadXml(__res);
                //} catch {
                //    _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                //    _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                //}

                //if (_xml != new XmlDocument()) {
                //    if (_xml.GetElementsByTagName("msgNo").Count == 1) {
                //        if (_xml.GetElementsByTagName("msgNo").Item(0).InnerText.Equals("01")) {
                //            _apiLog.wStatus = "C";
                //        }
                //    }

                //    if (_apiLog.wStatus != "C") {
                //        _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                //        _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                //    }
                //}

                ApiSofitelFxRateResult _resResult = JsonConvert.DeserializeObject<ApiSofitelFxRateResult>(__res);

                if (_resResult != null) {
                    if (_resResult.msgNo.Trim() == "01") {
                        _apiLog.wStatus = "C";
                        _apiLog.wResponse = "Push Success.";
                        //} else if (_resResult.Code.Trim() == "11") {
                        //    pApiLog.wStatus = "C";
                        //    pApiLog.wResponse = "Invalid Phone List." + Environment.NewLine + _responseStr;
                        //    QueueInfo.AddApiLogDone(pApiLog.RowID, _responseStr);
                    } else {
                        _apiLog.wFailCnt++;
                        _apiLog.wResponse = __res;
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
