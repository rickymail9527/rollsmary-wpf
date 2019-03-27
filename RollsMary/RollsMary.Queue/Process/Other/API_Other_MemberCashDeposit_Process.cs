using RollsMary.Queue.DataContext;
using RollsMary.Queue.Helper;
using System;
using System.Linq;
using System.Xml;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessOtherMemberCashDeposit(object data) {
            var _apiLog = data as GetApiLogQueueResult;
            string __res = string.Empty;
            string __postData = string.Empty;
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
                    if (_apiLog.wApiName == ENUM_API_NAME.member_cash_deposit.ToString()) {
                        GetAgentCardCashTran_QueueResult _cardCash = __info.GetAgentCardCashTran_Queue(_apiLog.wReferRID).FirstOrDefault();
                        if (_xml.GetElementsByTagName("ResponseCode").Count == 1 && _cardCash != null) {
                            if (_xml.GetElementsByTagName("ResponseCode").Item(0).InnerText.Equals("1")) {
                                Decimal _bal = Convert.ToDecimal(_xml.GetElementsByTagName("Balance").Item(0).InnerText);
                                string _txNo = _xml.GetElementsByTagName("TxNo").Item(0).InnerText;

                                _cardCash.wBal = _bal;
                                _cardCash.wTxNo = _txNo;
                                _apiLog.wStatus = "C";
                            }
                        }
                        else {
                            _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                            _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                        }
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

                //WriteEventLog("Enhandled Exception: [" + _apiLog.wApiName + "]" + _apiLog.wResponse);
            }

            __info.UpdateApiLog(_apiLog);
        }
    }
}
