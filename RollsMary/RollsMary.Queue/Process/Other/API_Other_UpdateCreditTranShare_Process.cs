using RollsMary.Queue.DataContext;
using System;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessOtherUpdateCreditTranShare(object data) {
            var _apiLog = data as GetApiLogQueueResult;
            string __res = string.Empty;
            string __postData = string.Empty;
            try {
                string _newShareHolder = "0";
                string _oldShareHolder = "0";
                GetCreditTran_QueueResult _data = __info.GetCreditTran_Queue(_apiLog.wReferRID, null, null).First();
                //eCreditTran _data = pDb.eCreditTran.Where(q => q.RowID == _apiLog.wReferRID).FirstOrDefault();
                if (_data == null) {
                    _apiLog.wStatus = "C";
                    _apiLog.wResponse = "eCreditTran return nothing";
                }
                else {
                    _newShareHolder = _data.wCapitalAmt > 0 ? "1" : "0";
                    GetCreditTran_QueueResult _lastData = __info.GetCreditTran_Queue(null, _data.wAgentCodeIn, "C").First();
                    //eCreditTran _lastData = pDb.eCreditTran.Where(q => q.wStatus == "C" && q.wAgentCodeIn == _data.wAgentCodeIn).OrderByDescending(q => q.wUpdDt).FirstOrDefault();
                    if (_lastData != null) {
                        if (_lastData.wCapitalAmt > 0) _oldShareHolder = "1";
                    }

                    if (_newShareHolder == _oldShareHolder) {
                        _apiLog.wStatus = "C";
                        _apiLog.wResponse = "[SYS: didnt sync, change capital amount only]";
                        _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                    }
                    else {
                        XElement _xml = new XElement("changeID",
                                                new XElement("recordKey", _data.wAgentCodeIn),
                                                new XElement("oldIdentity", "0"),
                                                new XElement("oldIsShareHolder", _newShareHolder),
                                                new XElement("newIdentity", "0"),
                                                new XElement("newIsShareHolder", _oldShareHolder),
                                                new XElement("changeDate", _data.wUpdDt.Value.ToString("yyyy-MM-dd HH:mm:ss"))
                                            );
                        __postData = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>" + _xml.ToString();
                        __res += __wsCrm.VIPShareHolderIDChange(__postData) + Environment.NewLine;
                        _apiLog.wStatus = getApiSucessOrNot(__res, _apiLog.wApiName);
                        if (_apiLog.wStatus == "O") _apiLog.wFailCnt += 1;

                        //Temp Send Email To Maureen
                        string _body = string.Empty;
                        GetAgent_QueueResult _a = __info.GetAgent_Queue(_data.wAgentCodeIn).FirstOrDefault();
                        if (_lastData == null && _data.wCapitalAmt > 0) {
                            _body = "新股東 " + _a.wAgentCode + " " + _a.wCName + " 入股 $" + _data.wCapitalAmt / 10000 + "萬";
                        }
                        else if (_data.wCapitalAmt != _lastData.wCapitalAmt) {
                            _body = _a.wAgentCode + " " + _a.wCName + " 股本 由 $" + _lastData.wCapitalAmt / 10000 + "萬 變更為 $" + _data.wCapitalAmt / 10000 + "萬";
                        }

                        //if (!string.IsNullOrEmpty(_body)) {
                        //    sendEmailByGmail(
                        //        __mSysTableLst.Where(q => q.wItemCode.Equals("GMAIL_ID")).FirstOrDefault().wValue,
                        //        __mSysTableLst.Where(q => q.wItemCode.Equals("GMAIL_PW")).FirstOrDefault().wValue,
                        //        "cr.mo@suncity-group.com", "股本變動", _body);
                        //}
                    }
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
                if (!string.IsNullOrEmpty(__postData))
                    _apiLog.wPostData = __postData;
                //WriteEventLog("Enhandled Exception: [" + _apiLog.wApiName + "]" + _apiLog.wResponse);
            }

              __info.UpdateApiLog(_apiLog);
        }
    }
}
