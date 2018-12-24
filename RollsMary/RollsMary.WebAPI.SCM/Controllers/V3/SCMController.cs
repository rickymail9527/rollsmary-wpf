using RollsMary.WebAPI.SCM.DataContext;
using RollsMary.WebAPI.SCM.Models.RequestModels;
using RollsMary.WebAPI.SCM.Models.ResponseModels;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Text.RegularExpressions;
using System.Web.Http;
using System.Web.Http.Results;

namespace RollsMary.WebAPI.SCM.Controllers.V3 {
    public class SCMController : ApiController {
        public string __cs = ConfigurationManager.ConnectionStrings["SUNERPConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["SUNERPConnectionString"].ConnectionString;

        [ActionName("get_version")]
        [HttpGet, HttpPost]
        public string GetVersion() {
            return "V3";
        }

        [ActionName("sync_game_history")]
        [HttpPost]
        public JsonResult<SyncGameHistRp> TelebetCustLogin([FromBody] SyncGameHistRt pRt) {
            SetTelebetGameHistResult _result = new SetTelebetGameHistResult();
            SyncGameHistRp _rp = new SyncGameHistRp();

            if (string.IsNullOrEmpty(pRt.pZoneCode) || pRt.pAdmissionID <= 0) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    using (SCMDataContext _dc = new SCMDataContext(__cs)) {


                    }
                    return Json(_rp);
                } catch (Exception _ex) {
                    _rp.msg = _ex.Message;
                }
            }

            return Json(_rp);
        }

        private void WriteApiLog(int pCompNo, string pApiName, string pQueryStr, string pPostData, string pTranType, string pSrc, string pResponse, Int64? pReferRID, string pStatus = "O", DateTime? pActionDt = null, string pType = "") {
            int? _errCode = 0;
            string _errMessage = "";
            using (SCMDataContext _dc = new SCMDataContext(__cs)) {
                _dc.WriteApiLog(pCompNo, pApiName, pQueryStr, pPostData, pTranType, pSrc, pResponse, 0, pReferRID, pStatus, pActionDt, pType, ref _errCode, ref _errMessage);
            }
        }

        #region ConvertTelNumberToSMSFormat
        private string ConvertTelNumberToSMSFormat(string pTelNumber) {
            string _rtn = "";
            using (SCMDataContext _dc = new SCMDataContext(__cs)) {
                List<int?> _dialCodeLst = _dc.GetCountryCode().Select(q => q.wDialCode).ToList<int?>();
                Regex _regex = new Regex(@"\+(" + string.Join("|", _dialCodeLst.ToArray()) + ")");

                foreach (Match match in _regex.Matches(pTelNumber)) {
                    pTelNumber = pTelNumber.Replace(match.Value, match.Value + "-");
                    _rtn = pTelNumber.Replace("--", "-");
                }

            }
            return _rtn;
        }
        #endregion

        private string GetErrMessage(string pErrCode) {
            string _msg = string.Empty;
            switch (pErrCode) {
                case "0001":
                    _msg = "Success";
                    break;
                case "1000":
                    _msg = "ERR_REQUIRED_ATTR_MISSING";
                    break;
                case "1001":
                    _msg = "ERR_INVALID_COMP_CD";
                    break;
                case "1002":
                    _msg = "ERR_INVALID_ZONE_CD";
                    break;
                case "1006":
                    _msg = "ERR_INVALID_USER_CODE";
                    break;
                case "1009":
                    _msg = "ERR_INVALID_FOLLOWER";
                    break;
                case "1038":
                    _msg = "Invalid value of Currency Code";
                    break;
                case "1039":
                    _msg = "Company not exist";
                    break;
                case "1067":
                    _msg = "Rolling Reservation Date is expired.";
                    break;
                case "1068":
                    _msg = "Rolling Reservation Date Exceed 2 days";
                    break;
                case "1070":
                    _msg = "Rolling Reservation ID not found";
                    break;
                case "2000":
                    _msg = "ERR_INVALID_BET_AMOUNT";
                    break;
                case "2003":
                    _msg = "ERR_INVALID_BET_RECORD";
                    break;
                case "2004":
                    _msg = "ERR_CREDIT_NOT_ENOUGH";
                    break;
                case "4003":
                    _msg = "Invalid Cash Amount";
                    break;
                case "4004":
                    _msg = "Credit not enough";
                    break;
                case "4007":
                    _msg = "ERR_ALREADY_BUY_CHIP";
                    break;
                case "4009":
                    _msg = "ERR_ALREADY_BUY_CHIP_ONCE";
                    break;
                case "5000":
                    _msg = "ERR_INVALID_LOGIN_INFO";
                    break;
                case "5001":
                    _msg = "ERR_INVALID_MEM_TYPE";
                    break;
                case "5002":
                    _msg = "ERR_INVALID_TOKEN";
                    break;
                case "5003":
                    _msg = "ERR_PASSWORD_MISMATCH";
                    break;
                case "5004":
                    _msg = "ERR_ACCOUNT_NOT_FOUND";
                    break;
                case "5005":
                    _msg = "ERR_ACCOUNT_NOT_ACTIVE";
                    break;
                case "5007":
                    _msg = "ERR_INVALID_MEMBER_INFO";
                    break;
                case "5009":
                    _msg = "Multi customer existing.";
                    break;
                case "5015":
                    _msg = "ERR_AGENT_NOT_FOUND";
                    break;
                case "5016":
                    _msg = "Password must be with minimum 6 characters";
                    break;
                case "5020":
                    _msg = "The old password is incorrect";
                    break;
                case "7001":
                    _msg = "ERR_INVALID_SESSION_ID";
                    break;
                case "7002":
                    _msg = "ERR_INVALID_ROLL_TRAN_ID";
                    break;
                case "7003":
                    _msg = "ERR_INVALID_ROLL_AMOUNT";
                    break;
                case "7004":
                    _msg = "ERR_MEMBER_EXIT_NOT_AVAILABLE";
                    break;
                case "7005":
                    _msg = "ERR_PREFUNDIN_MEMBER";
                    break;
                case "7006":
                    _msg = "ERR_MEMBER_ALREADY_EXIT";
                    break;
                case "7008":
                    _msg = "ERR_TIMEOUT_EXPIRED";
                    break;
                case "7013":
                    _msg = "Transaction has been done successfully already";
                    break;
                case "7032":
                    _msg = "Agent cannot decrease winloss when balance is equal or less than 0.";
                    break;
                case "7033":
                    _msg = "Agent cannot increase winloss when balance is equal or more than 0.";
                    break;
                case "7034":
                    _msg = "Invalid value edit customer winloss.";
                    break;
                case "7042":
                    _msg = "Rollex Register Telephone Fail.";
                    break;
                case "7043":
                    _msg = "You cannot make appointment for the member when he/she submitted Rolling request.";
                    break;
                case "7046":
                    _msg = "You have no appointment for modify or cancel.";
                    break;
                case "7047":
                    _msg = "Cannot add Rolling Reservation to this Member because there is one already.";
                    break;
                case "7057":
                    _msg = "Cannot update Rolling record because there is settle already.";
                    break;
                case "7060":
                    _msg = "Create Account Success but up level account credit not enough.";
                    break;

                //case "7081":
                //    _msg = "Check sum not match";
                //    break;

                case "999":
                    _msg = "ERR_SYSTEM_FAILED";
                    break;


                default:
                    _msg = "ERR_UNHANDLE_ERR";
                    break;
            };
            return _msg;
        }

    }
}