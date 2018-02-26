using RollsMary.Queue.DataContext;
using System;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessOtherUpdateMemberCard(object data) {
            var _apiLog = data as GetApiLogQueueResult;
            string __res = string.Empty;
            string __postData = string.Empty;
            try {
                GetAgentCard_QueueResult _data = __info.GetAgentCard_Queue(_apiLog.wReferRID).FirstOrDefault();
                if (_data == null) {
                    _apiLog.wStatus = "C";
                    _apiLog.wResponse = "mAgentCard return nothing";
                }
                else {
                    XElement _xml = new XElement("contacts",
                                        new XElement("contact",
                                            new XElement("recordKey", _data.wAgentCodeIn),
                                            new XElement("membershipCards",
                                                new XElement("membershipCard",
                                                    new XElement("cardKey", _data.wCardCodeIn),
                                                    new XElement("cardNumber", _data.wCardNo),
                                                    new XElement("chineseName", _data.wCName_Last + " " + _data.wCName_First),
                                                    new XElement("documentNumber", _data.wCardNo),
                                                    new XElement("phone", _data.wTelNo),
                                                    new XElement("cardType", _data.wType == "30" ? "standard" : _data.wType),
                                                    new XElement("spendings", 0)
                                                )
                                                )
                                            )
                                        );
                    __postData = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>" + _xml.ToString();

                    _apiLog.wPostData = __postData;
                    __res += __wsCrm.ImportCard(__postData + Environment.NewLine);
                    _apiLog.wStatus = getApiSucessOrNot(__res, _apiLog.wApiName);
                    if (_apiLog.wStatus == "O") _apiLog.wFailCnt += 1;
                }

                if (!string.IsNullOrEmpty(__postData))
                    _apiLog.wPostData = __postData;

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
        }
    }
}
