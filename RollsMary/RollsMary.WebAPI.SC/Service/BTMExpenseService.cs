using RollsMary.Share;
using RollsMary.Share.Resources;
using RollsMary.WebAPI.SC.Models.RequestModel;
using System.Linq;

namespace RollsMary.WebAPI.SC.Service {
    public class BTMExpenseService {
        private readonly WebApiInfo _webApiInfo = new WebApiInfo();

        public void NotifyExpense(SC_NotifyExpenseRt pRt, ref string pErrMsg) {
            var sNotifyUrl = _webApiInfo.GetSysTable_ByItemCode(new GetSysTable_ByItemCodeRt() { pItemCode = "SUN_WALLET_NOTIFY_EXPENSE_URL" }, ref pErrMsg).Select(s => s.wValue).FirstOrDefault();

            if (!string.IsNullOrWhiteSpace(sNotifyUrl)) {
                bool isRequestNotFound = true;
                if (pRt.requestId > 0) {
                    var record = _webApiInfo.BTM_GetCheckExpense(pRt.requestId);//use agent code to search agent info
                    if (record != null) {
                        isRequestNotFound = false;
                        switch (record.wProcessID) {
                            case "RESPONSE_SUCCESS":
                                pRt.code = 1;
                                pRt.message = "Success";
                                break;
                            case "RESPONSE_ERROR":
                                pRt.code = 0;
                                pRt.message = "Error";
                                break;
                            case "REQUEST_CHECKING":
                                pRt.code = 1000;
                                pRt.message = Lang.txtRequestChecking;
                                break;
                            case "RESPONSE_FAIL":
                                pRt.code = 2000;
                                pRt.message = Lang.txtNotEnoughPoint;
                                break;
                        }
                    }
                }
                if (isRequestNotFound) {
                    pRt.code = 20000011;
                    pRt.message = "RequestID Not Found";
                }
                sNotifyUrl = sNotifyUrl.Replace("{requestId}", pRt.requestId.ToString());
                sNotifyUrl = sNotifyUrl.Replace("{code}", pRt.code.ToString());
                //Dictionary<string, string> dict = new Dictionary<string, string>();
                //dict.Add("requestId", pRt.requestId.ToString());
                //dict.Add("deviceId", pRt.deviceId ?? string.Empty);
                //dict.Add("code", pRt.code.ToString());
                //dict.Add("message", pRt.message);
                //dict.Add("agent_codein", pRt.agent_codein);
                //dict.Add("btm_card_no", pRt.btm_card_no);
                //dict.Add("currency", pRt.currency);
                //dict.Add("amount", pRt.amount.ToString());
                //dict.Add("tx_type", pRt.tx_type.ToString());
                //dict.Add("pos_position", pRt.pos_position);
                //dict.Add("exp_remarks", pRt.exp_remarks);
                //string res = Utils.PostDataToRESTSimple(sNotifyUrl, JsonConvert.SerializeObject(pRt), "JSON2");
                string res = Utils.GetDataFromRESTSimple(sNotifyUrl);
                //string postData = Utils.CreateFormattedPostRequest(dict, false);
                _webApiInfo.SetPostrUrlLog("BTM_NotifyUrl", sNotifyUrl, string.Empty, res, pRt.requestId);
            }
        }
    }
}