using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Web.Http;
using System.Web.Http.Results;
using System.Xml.Linq;
using AcsFabric.Data.Helper;
using RollsMary.Share.WebAPI.Helper;
using RollsMary.Share.WebAPI.Resources;
using RollsMary.WebAPI.SCM.DataContext;
using RollsMary.WebAPI.SCM.Info;
using RollsMary.WebAPI.SCM.Models.RequestModels.V4;
using RollsMary.WebAPI.SCM.Models.ResponseModels.V4;

namespace RollsMary.WebAPI.SCM.Controllers.V4 {
    public class MTBController : ApiController {
        public string __cs = ConfigurationManager.ConnectionStrings["SUNERPConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["SUNERPConnectionString"].ConnectionString;
        public string __csMary = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;



        [ActionName("getVersion")]
        [HttpGet, HttpPost]
        public string GetVersion() {
            return "V4";
        }

        //internal check telebet customer's password
        [ActionName("intCheckTelebetCustomer")]
        [HttpPost]
        public IHttpActionResult IntCheckTelebetCustomer([FromBody] IntCheckTelebetCustomerRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.IntCheckTelebetCustomer(pRt);
            return Ok(_rp);
        }

        #region Gunner Apps Call
        //對槍手行動碼
        [ActionName("getUserInfoByActionCode")]
        [HttpPost]
        public IHttpActionResult GetUserInfoByActionCode([FromBody] GetUserInfoByActionCodeRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.GetUserInfoByActionCode(pRt);
            return Ok(_rp);
        }

        //設定槍手類型
        [ActionName("setGunnerType")]
        [HttpPost]
        public IHttpActionResult SetGunnerType([FromBody] SetGunnerTypeRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.SetGunnerType(pRt);
            return Ok(_rp);
        }

        #endregion

        #region Game Operator Call
        //客人登入
        [ActionName("gameOperatorLogin")]
        [HttpPost]
        public IHttpActionResult GameOperatorLogin([FromBody] GameOperatorLoginRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.GameOperatorLogin(pRt);
            return Ok(_rp);
        }

        //客人買賣點數
        [ActionName("gameOperatorFundInOut")]
        [HttpPost]
        public IHttpActionResult GameOperatorFundInOut([FromBody] GameOperatorFundInOutRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.GameOperatorFundInOut(pRt);
            return Ok(_rp);
        }
        #endregion

        #region Admin Site Call
        //拎客人List

        #endregion

        #region Agent Site Call
        [ActionName("agentLogin")]
        [HttpPost]
        public IHttpActionResult AgentLogin([FromBody] AgentLoginRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.AgentLogin(pRt);
            return Ok(_rp);
        }

        [ActionName("checkAgentSiteLogin")]
        [HttpPost]
        public IHttpActionResult CheckAgentSiteLogin([FromBody] CheckAgentSiteLoginRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.CheckAgentSiteLogin(pRt);
            return Ok(_rp);
        }

        [ActionName("setAgentLoginPw")]
        [HttpPost]
        public IHttpActionResult SetAgentLoginPw([FromBody] SetAgentLoginPwRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.SetAgentLoginPw(pRt);
            return Ok(_rp);
        }

        [ActionName("upLvlCustLogin")]
        [HttpPost]
        public IHttpActionResult UpLvlCustLogin([FromBody] UpLvlCustLoginRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.UpLvlCustLogin(pRt);
            return Ok(_rp);
        }

        [ActionName("cageLogin")]
        [HttpPost]
        public IHttpActionResult CageLogin([FromBody] CageLoginRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.CageLogin(pRt);
            return Ok(_rp);
        }

        [ActionName("newTelebetCust")]
        [HttpPost]
        public IHttpActionResult NewTelebetCustomer([FromBody] NewTelebetCustomerRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.NewTelebetCustomer(pRt);
            return Ok(_rp);
        }

        // 2023-12-14 Osborn add, BM requirement
        [ActionName("newTelebetBMCust")]
        [HttpPost]
        public IHttpActionResult NewTelebetBMCustomer([FromBody] NewTelebetBMCustomerRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.NewTelebetBMCustomer(pRt);
            return Ok(_rp);
        }

        [ActionName("updateTelebetCust")]
        [HttpPost]
        public IHttpActionResult UpdateTelebetCustomer([FromBody] UpdateTelebetCustomerRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.UpdateTelebetCustomer(pRt);
            return Ok(_rp);
        }

        [ActionName("getCustSummaryByAgent")]
        [HttpPost]
        public IHttpActionResult GetCustSummaryByAgent([FromBody] GetCustSummaryByAgentRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.GetCustSummaryByAgent(pRt);
            return Ok(_rp);
        }

        [ActionName("getCustSummaryByUpLvlCust")]
        [HttpPost]
        public IHttpActionResult GetCustSummaryByUpLvlCust([FromBody] GetCustSummaryByUpLvlCustRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.GetCustSummaryByUpLvlCust(pRt);
            return Ok(_rp);
        }

        [ActionName("getCustSummaryByCage")]
        [HttpPost]
        public IHttpActionResult GetCustSummaryByCage([FromBody] GetCustSummaryByCageRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.GetCustSummaryByCage(pRt);
            return Ok(_rp);
        }

        [ActionName("editCustPoint")]
        [HttpPost]
        public IHttpActionResult EditCustPoint([FromBody] EditCustPointRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.EditCustPoint(pRt);
            return Ok(_rp);
        }

        [ActionName("editCustWinloss")]
        [HttpPost]
        public IHttpActionResult EditCustWinLoss([FromBody] EditCustWinLossRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.EditCustWinLoss(pRt);
            return Ok(_rp);
        }

        [ActionName("getTelebetWalletBal")]
        [HttpPost]
        public IHttpActionResult GetTelebetWalletBal([FromBody] GetTelebetWalletBalRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.GetTelebetWalletBal(pRt);
            return Ok(_rp);
        }

        [ActionName("telebetAssignPoint")]
        [HttpPost]
        public IHttpActionResult TelebetAssignPoint([FromBody] TelebetAssignPointRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.TelebetAssignPoint(pRt);
            return Ok(_rp);
        }

        [ActionName("telebetPremiumAssignPoint")]
        [HttpPost]
        public IHttpActionResult TelebetPremiumAssignPoint([FromBody] TelebetPremiumAssignPointRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.TelebetPremiumAssignPoint(pRt);
            return Ok(_rp);
        }

        [ActionName("getTelebetCreditTran")]
        [HttpPost]
        public IHttpActionResult GetTelebetCreditTran([FromBody] GetTelebetCreditTranRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.GetTelebetCreditTran(pRt);
            return Ok(_rp);
        }

        [ActionName("getAgentDetails")]
        [HttpPost]
        public IHttpActionResult GetAgentDetails([FromBody] GetAgentDetailsRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.GetAgentDetails(pRt);
            return Ok(_rp);
        }

        [ActionName("getCageDetails")]
        [HttpPost]
        public IHttpActionResult GetCageDetails([FromBody] GetCageDetailsRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.GetCageDetails(pRt);
            return Ok(_rp);
        }

        [ActionName("telebetWalletTran")]
        [HttpPost]
        public IHttpActionResult GetTelebetWalletTran([FromBody] GetTelebetWalletTranRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.GetTelebetWalletTran(pRt);
            return Ok(_rp);
        }
        #endregion

        #region SCM / EasyBet Call
        [ActionName("telebetCustLogin")]
        [HttpPost]
        public IHttpActionResult TelebetCustLogin([FromBody] TelebetCustLoginRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.TelebetCustLogin(pRt);
            return Ok(_rp);
        }

        [ActionName("telebetFundOut")]
        [HttpPost]
        public IHttpActionResult TelebetFundOut([FromBody] TelebetFundOutRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.TelebetFundOut(pRt);
            return Ok(_rp);
        }

        [ActionName("telebetExit")]
        [HttpPost]
        public IHttpActionResult TelebetExit([FromBody] TelebetExitRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.TelebetExit(pRt);
            return Ok(_rp);
        }

        [ActionName("syncGameHistory")]
        [HttpPost]
        public IHttpActionResult SyncGameHistory([FromBody] SyncGameHistRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.SyncGameHistory(pRt);
            return Ok(_rp);
        }

        [ActionName("telebetFundInRequest")]
        [HttpPost]
        public IHttpActionResult TelebetFundInRequest([FromBody] TelebetFundInRequestRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.TelebetFundInRequest(pRt);
            return Ok(_rp);
        }

        [ActionName("easybetFundInRequest")]
        [HttpPost]
        public IHttpActionResult EasybetFundInRequest([FromBody] EasybetFundInRequestRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.EasybetFundInRequest(pRt);
            return Ok(_rp);
        }

        [ActionName("telebetFundInFromEasyBet")]
        [HttpPost]
        public IHttpActionResult TelebetFundInFromEasyBet([FromBody] TelebetFundInFromEasyBetRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.TelebetFundInFromEasyBet(pRt);
            return Ok(_rp);
        }

        [ActionName("changeZone")]
        [HttpPost]
        public IHttpActionResult ChangeZone([FromBody] ChangeZoneRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.ChangeZone(pRt);
            return Ok(_rp);
        }

        [ActionName("setCustomerLoginPw")]
        [HttpPost]
        public IHttpActionResult SetCustomerLoginPw([FromBody] SetCustomerLoginPwRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.SetCustomerLoginPw(pRt);
            return Ok(_rp);
        }
        #endregion

        [ActionName("setTelebetRequestAccount")]
        [HttpPost]
        public JsonResult<SetTelebetRequestAccountRp> SetTelebetRequestAccount([FromBody] SetTelebetRequestAccountRt pRt) {
            SetTelebetRequestAccountRp _rp = new SetTelebetRequestAccountRp();
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (pRt == null || string.IsNullOrWhiteSpace(pRt.FirstName)
                || string.IsNullOrWhiteSpace(pRt.LastName)
                || string.IsNullOrWhiteSpace(pRt.CurrCode)
                || string.IsNullOrWhiteSpace(pRt.IsReadyRemittance)
                || string.IsNullOrWhiteSpace(pRt.IVRPwd)
                || string.IsNullOrWhiteSpace(pRt.TelbPwd)
                //|| string.IsNullOrWhiteSpace(pRt.ApprovedStatus)
                //|| string.IsNullOrWhiteSpace(pRt.WorldCheckStatus)
                //|| string.IsNullOrWhiteSpace(pRt.RecStatus)
                //|| string.IsNullOrWhiteSpace(pRt.RecordState)
                ) {
                _rp.Code = "1000";
                _rp.Message = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    if (string.IsNullOrEmpty(pRt.ApprovedStatus)) {
                        pRt.ApprovedStatus = "I";
                    }
                    if (string.IsNullOrEmpty(pRt.WorldCheckStatus)) {
                        pRt.WorldCheckStatus = "I";
                    }
                    if (string.IsNullOrEmpty(pRt.RecStatus)) {
                        pRt.RecStatus = "I";
                    }
                    if (string.IsNullOrEmpty(pRt.RecordState)) {
                        pRt.RecordState = "I";
                    }

                    if (!string.IsNullOrWhiteSpace(pRt.IVRPwd)) {
                        pRt.IVRPwd = AcsUtils.SHA1(pRt.IVRPwd);
                    }
                    if (!string.IsNullOrWhiteSpace(pRt.TelbPwd)) {
                        pRt.TelbPwd = AcsUtils.SHA1(pRt.TelbPwd);
                    }

                    if (pRt.FrontImageByte != null && pRt.FrontImageByte.Count() > 0) {
                        pRt.FrontImageByteM = Utils.ResampleJPG(pRt.FrontImageByte, 750);
                        pRt.FrontImageByteS = Utils.ResampleJPG(pRt.FrontImageByte, 75);
                    }

                    if (pRt.BackImageByte != null && pRt.BackImageByte.Count() > 0) {
                        pRt.BackImageByteM = Utils.ResampleJPG(pRt.BackImageByte, 750);
                        pRt.BackImageByteS = Utils.ResampleJPG(pRt.BackImageByte, 75);
                    }

                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        SCM_GetTelebetTranLstResult _telebetTranLstResult = new SCM_GetTelebetTranLstResult();

                        XElement pXML = null;
                        string _pXMLStr = Transform.ToXML<SetTelebetRequestAccountRt>(new List<SetTelebetRequestAccountRt>() { pRt }).InnerXml;
                        pXML = XElement.Parse(_pXMLStr);
                        _dc.SCM_SetTelebetRequestAccount(pXML, 10, 0, "", 'N', ref _errCode, ref _errMsg);

                        if (_errCode == 0) {
                            _rp.Code = "0001";
                            _rp.Message = "Success";
                        } else {
                            _rp.Code = "999";
                            _rp.Message = _errMsg;
                        }
                    }
                } catch (Exception _ex) {
                    _rp.Code = "999";
                    _rp.Message = _ex.Message;
                }
            }

            return Json(_rp);
        }

        [ActionName("setTelebetPropsChipTran")]
        [HttpPost]
        public IHttpActionResult SetTelebetPropsChipTran([FromBody] SetTelebetPropsChipTranRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.SetTelebetPropsChipTran(pRt);
            return Ok(_rp);
        }

        #region 海外現場路紙機收本金/輸贏數/離枱數
        [ActionName("setPitGamingInfo")]
        [HttpPost]
        public IHttpActionResult SetPitGamingInfo([FromBody] SetPitGamingInfoRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.SetPitGamingInfo(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 電投/好E投實時下水監察訊息
        [ActionName("telebetMonitoringSms")]
        [HttpPost]
        public IHttpActionResult TelebetMonitoringSMS([FromBody] TelebetMonitoringSMSRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.TelebetMonitoringSMS(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 營運電投轉枱追蹤訊息
        [ActionName("opTelebetMonitoringSms")]
        [HttpPost]
        public IHttpActionResult OpTelebetMonitoringSMS([FromBody] OpTelebetMonitoringSMSRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.OpTelebetMonitoringSMS(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 第一口電投訊息(E城)
        [ActionName("startTeleBettingSms")]
        [HttpPost]
        public IHttpActionResult StartTeleBettingSMS([FromBody] StartTeleBettingSMSRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.StartTeleBettingSMS(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 重發密碼（代理戶口/電投戶口）（E城)
        [ActionName("resendPassword")]
        [HttpPost]
        public IHttpActionResult ResendPassword([FromBody] ResendPasswordRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.ResendPassword(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 代理登入密碼（代理戶口）（E城）
        [ActionName("resetPassword")]
        [HttpPost]
        public IHttpActionResult ResetPassword([FromBody] ResetPasswordRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.ResetPassword(pRt);
            return Ok(_rp);
        }
        #endregion


        [ActionName("getCurrFxRateList")]
        [HttpPost]
        public IHttpActionResult GetCurrFxRateList([FromBody] GetCurrFxRateListRt pRt) {
            DataAccessObjectV4 _dao = new DataAccessObjectV4();
            var _rp = _dao.GetCurrFxRateList(pRt);
            return Ok(_rp);
        }



        /// <summary>
        /// Provide action code plain text and get User RowId, return 0 if action code incorrect.
        /// </summary>
        private long GetUserRidByActionCode(string pActionCode) {
            long _rtn = 0;

            SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
            _symCrpt.Salt = Lang.wSalt;
            string _actionCodeCypher = _symCrpt.Encrypt(pActionCode);
            try {
                using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                    var _result = _dc.GetUsrRidByActionCode(pActionCode);
                    if (_result.Any()) {
                        _rtn = _result.Select(q => q.RowID).FirstOrDefault();
                    }
                }
            } catch { };

            return _rtn;
        }

    }
}
