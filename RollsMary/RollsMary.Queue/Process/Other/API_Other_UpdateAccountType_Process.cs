using RollsMary.Queue.DataContext;
using System;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessOtherUpdateAccountType(object data) {
            var _apiLog = data as GetApiLogQueueResult;
            string __res = string.Empty;
            string __postData = string.Empty;
            try {
                GetAgentAccountTypeTran_ByRowIDResult _data = __info.GetAgentAccountTypeTran_ByRowID(_apiLog.wReferRID).FirstOrDefault();
                if (_data == null) {
                    _apiLog.wStatus = "C";
                    _apiLog.wResponse = "eAgentAccountTypeTran return nothing";
                }
                else {
                    XElement _xml = new XElement("changeID",
                                            new XElement("recordKey", _data.wAgentCodeIn),
                                            new XElement("oldIdentity", _data.wAccountTypeFm),
                                            new XElement("oldIsShareHolder", "0"),
                                            new XElement("newIdentity", _data.wAccountTypeTo),
                                            new XElement("newIsShareHolder", "0"),
                                            new XElement("changeDate", _data.wUpdDt.Value.ToString("yyyy-MM-dd HH:mm:ss"))
                                        );
                    __postData = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>" + _xml.ToString();
                    __res += __wsCrm.VIPShareHolderIDChange(__postData) + Environment.NewLine;
                    _apiLog.wStatus = getApiSucessOrNot(__res, _apiLog.wApiName);
                    if (_apiLog.wStatus == "O") _apiLog.wFailCnt += 1;
                }

                if (!string.IsNullOrEmpty(__postData)) {
                    _apiLog.wPostData = __postData;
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
                if (!string.IsNullOrEmpty(__postData)) {
                    _apiLog.wPostData = __postData;
                }
                //WriteEventLog("Enhandled Exception: [" + _apiLog.wApiName + "]" + _apiLog.wResponse);
            }

              __info.UpdateApiLog(_apiLog);
        }
    }
}
