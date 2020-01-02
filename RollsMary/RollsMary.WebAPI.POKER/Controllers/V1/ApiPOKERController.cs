using Newtonsoft.Json;
using RollsMary.WebAPI.POKER.Info;
using RollsMary.WebAPI.POKER.Models;
using RollsMary.WebAPI.POKER.Models.RequestModels;
using RollsMary.WebAPI.POKER.Models.ResponseModels;
using System.Collections.Generic;
using System.Net.Http;
using System.Web.Http;
using System.Web.Http.Results;

namespace RollsMary.WebAPI.POKER.Controllers.V1 {

    public class ApiPOKERController : ApiController {

        //0.1 user_login
        [ActionName("user_login")]
        [HttpPost]
        public JsonResult<CageLoginRp> UserLogin([FromBody] CageLoginRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.CageLogin(pRt);

            return Json(_rp);
        }

        //0.2 player_login
        [ActionName("player_login")]
        [HttpPost]
        public JsonResult<List<AgentLoginRp>> AgentLogin([FromBody] AgentLoginRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.AgentLogin(pRt);

            return Json(_rp);
        }

        //0.3 test_encrypt
        [ActionName("test_encrypt")]
        [HttpPost]
        public JsonResult<EncryptRp> TestEncrypt([FromBody] EncryptRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.TestEncrypt(pRt);

            return Json(_rp);
        }

        //1.1 GetAgentProfile
        [ActionName("get_agent_profile")]
        [HttpPost]
        public JsonResult<GetAgentProfileRp> GetAgentProfile([FromBody] GetAgentProfileRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentProfile(pRt);

            return Json(_rp);
        }

        //1.2 GetTeam
        [ActionName("get_team")]
        [HttpPost]
        public JsonResult<GetTeamRp> GetTeam() {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetTeam();

            return Json(_rp);
        }

        //1.3 GetTeamMemberList
        [ActionName("get_team_agent_list")]
        [HttpPost]
        public JsonResult<GetTeamAgentListRp> GetTeamAgentList([FromBody] GetTeamAgentListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetTeamAgentList(pRt);

            return Json(_rp);
        }

        //1.4 GetPokerTranLst -- admin site 場面list
        [ActionName("get_poker_tran_lst")]
        [HttpPost]
        public JsonResult<GetPokerTranLstRp> GetPokerTranLst([FromBody] GetPokerTranLstRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var setting = new JsonSerializerSettings();
            setting.DateTimeZoneHandling = DateTimeZoneHandling.Utc;
            var _rp = _dao.GetPokerTranLst(pRt);
            return Json(_rp, setting);
        }

        //1.5 GetPokerTranAgentLst --PitPad 場面List
        [ActionName("get_poker_tran_agent_lst")]
        [HttpPost]
        public JsonResult<GetPokerTranAgentLstRp> GetPokerTranAgentLst([FromBody] GetPokerTranAgentLstRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetPokerTranAgentLst(pRt);
            return Json(_rp);
        }


        //1.6 GetPokerTranDtl --admin site 場面 數Detail
        [ActionName("get_poker_tran_dtl")]
        [HttpPost]
        public JsonResult<GetPokerTranDtlRp> GetPokerTranDtl([FromBody] GetPokerTranDtlRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetPokerTranDtl(pRt);

            return Json(_rp);
        }

        //1.7 GetComp
        [ActionName("get_comp")]
        [HttpPost]
        public JsonResult<GetCompRp> GetComp() {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetComp();

            return Json(_rp);
        }


        //1.8 SetProcessPokerTran  Admin Site 開局
        [ActionName("set_process_poker_tran")]
        [HttpPost]
        public ResponseBaseModel SetProcessPokerTran([FromBody] SetProcessPokerTranPokerRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetProcessPokerTran(pRt);

            return _rp;
        }

        //2.0 GenInsuranceRatio 保險on hold
        //[ActionName("gen_insurance_ratio")]
        //[HttpPost]
        //public JsonResult<GenInsuranceRationRp> GenInsuranceRatio([FromBody] GenInsuranceRationRt pRt) {
        //    DataAccessObject _dao = new DataAccessObject();
        //    var _rp = _dao.GenInsuranceRatio(pRt);

        //    return Json(_rp);
        //}

        //2.1 SetPokerSettlement
        [ActionName("set_poker_tran_settlement")]
        [HttpPost]
        public ResponseBaseModel SetPokerSettlement([FromBody] SetPokerSettlementRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            //pRt.ActionType = 'F';
            var _rp = _dao.SetPokerSettlement(pRt, "set_poker_tran_settlement");

            return _rp;
        }

        //2.2 SetPokerTranAgentLeave
        [ActionName("set_poker_tran_agent_leave")]
        [HttpPost]
        public ResponseBaseModel SetPokerTranAgentLeave([FromBody] SetPokerSettlementRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            //pRt.ActionType = 'L';
            var _rp = _dao.SetPokerSettlement(pRt, "set_poker_tran_agent_leave");

            return _rp;
        }

        //2.3 SetPokerInsRatio  --ON HOLD
        //[ActionName("set_poker_ins_ratio")]
        //[HttpPost]
        //public ResponseBaseModel SetPokerInsRatio([FromBody] SetPokerInsRatioRt pRt) {
        //    DataAccessObject _dao = new DataAccessObject();
        //    var _rp = _dao.SetPokerInsRatio(pRt);

        //    return _rp;
        //}

        //2.4 GetPokerInsTranDtl 保險on hold
        //[ActionName("get_poker_ins_tran_dtl")]
        //[HttpPost]
        //public GetPokerInsTranDtlRp GetPokerInsTranDtl([FromBody] GetPokerInsTranDtlRt pRt) {
        //    DataAccessObject _dao = new DataAccessObject();
        //    var _rp = _dao.GetPokerInsTranDtl(pRt);

        //    return _rp;
        //}

        //2.5 GetPokerInsTranEdit 保險on hold
        //[ActionName("get_poker_ins_tran_edit")]
        //[HttpPost]
        //public GetPokerInsTranEditRp GetPokerInsTranDtl([FromBody] GetPokerInsTranEditRt pRt) {
        //    DataAccessObject _dao = new DataAccessObject();
        //    var _rp = _dao.GetPokerInsTranEdit(pRt);

        //    return _rp;
        //}


        ////2.7 SetPokerInsTranDtl 保險on hold
        //[ActionName("set_poker_ins_tran_dtl")]
        //[HttpPost]
        //public ResponseBaseModel SetPokerInsTranDtl([FromBody] SetPokerInsTranDtlRt pRt) {
        //    DataAccessObject _dao = new DataAccessObject();
        //    var _rp = _dao.SetPokerInsTranDtl(pRt);

        //    return _rp;
        //}

        //2.8 SetPokerAgentAddCapitalRequest  -- PitPad 要求加彩
        [ActionName("set_poker_add_capital_request")]
        [HttpPost]
        public ResponseBaseModel SetPokerAddCapitalRequest([FromBody] SetPokerAddCapitalRequestRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetPokerAddCapitalRequest(pRt);

            return _rp;
        }

        //2.9 SetPokerInsuranceSettlement 保險on hold
        [ActionName("set_poker_insurance_settlement")]
        [HttpPost]
        public ResponseBaseModel SetPokerInsuranceSettlement([FromBody] SetPokerSettlementRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            pRt.ActionType = 'S';
            var _rp = _dao.SetPokerSettlement(pRt, "set_poker_insurance_settlement");

            return _rp;
        }

        //3.0 SetProcessPokerTranAgent --PitTran 新增, 修改, 本金離台備註, 離場 
        [ActionName("set_process_poker_tran_agent")]
        [HttpPost]
        public ResponseBaseModel SetProcessPokerTranAgent([FromBody] SetProcessPokerTranAgentRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetProcessPokerTranAgent(pRt);

            return _rp;
        }

        //3.1 SetProcessPokerPlayerQueue
        //[ActionName("set_process_poker_player_queue")]
        //[HttpPost]
        //public ResponseBaseModel SetProcessPokerPlayerQueue([FromBody] SetProcessPokerPlayerQueueRt pRt) {
        //    DataAccessObject _dao = new DataAccessObject();
        //    var _rp = _dao.SetProcessPokerPlayerQueue(pRt);

        //    return _rp;
        //}

        //3.2 GetPokerReserveLst --admin site get 排隊
        [ActionName("get_poker_reserve_lst")]
        [HttpPost]
        public JsonResult<GetPokerReserveLstRp> GetPokerReserveLst([FromBody] GetPokerReserveLstRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetPokerReserveLst(pRt);

            return Json(_rp);
        }

        //3.3 set_poker_reserve --apps 排隊
        [ActionName("set_poker_reserve")]
        [HttpPost]
        public ResponseBaseModel SetPokerReserve([FromBody] SetPokerReserveLstRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetPokerReserve(pRt);

            return _rp;
        }
        //3.9 GetPokerPlayerSummary --apps 戰鬥力
        [ActionName("get_poker_player_summary")]
        [HttpPost]
        public JsonResult<List<GetPokerPlayerSummaryRp>> GetPokerPlayerSummary([FromBody] GetPokerPlayerSummaryRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetPokerPlayerSummary(pRt);

            return Json(_rp);
        }

        //3.5 get_poker_table_seat_list -- Poker Game 坐位list
        [ActionName("get_poker_table_seat_list")]
        [HttpPost]
        public JsonResult<List<GetPokerTableSeatLstRp>> GetPokerTableSeatLst([FromBody] GetPokerTableSeatLstRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetPokerTableSeatLst(pRt);

            return Json(_rp);
        }


        //3.6 get_poker_agent_add_capital_dtl -- 加彩明細
        [ActionName("get_poker_agent_add_capital_dtl")]
        [HttpPost]
        public JsonResult<List<GetPokerAgentAddCapitalDtlRp>> GetPokerAgentAddCapitalDtl([FromBody] GetPokerAgentAddCapitalDtlRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetPokerAgentAddCapitalDtl(pRt);

            return Json(_rp);
        }

        //3.7 set_poker_rolling_card -- Pit 場面 加客人時Gen 轉碼卡
        [ActionName("set_poker_rolling_card")]
        [HttpPost]
        public JsonResult<SetPokerRollingCardRp> SetPokerRollingCard([FromBody] SetPokerRollingCardRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetPokerRollingCard(pRt);
            return Json(_rp);
        }

        //4.1
        [ActionName("forgotPassword")]
        [HttpPost]
        public JsonResult<GetForgotPasswordRp> GetForgotPassword([FromBody] GetForgotPasswordRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetForgotPassword(pRt);
            return Json(_rp);
        }

        //4.2
        [ActionName("sendTPWD")]
        [HttpPost]
        public JsonResult<SetSendTPWDRp> SetSendTPWD([FromBody] SetSendTPWDRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetSendTPWD(pRt);
            return Json(_rp);
        }

        //4.3
        [ActionName("getVerificationCode")]
        [HttpPost]
        public JsonResult<SetSendTPWDRp> SetVerificationCode([FromBody] SetSendTPWDRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetVerificationCode(pRt);
            return Json(_rp);
        }

        //4.4
        [ActionName("validateTPWD")]
        [HttpPost]
        public JsonResult<ResetPasswordRp> ValidateTPWD([FromBody] ValidateTPWDRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.ValidateTPWD(pRt);
            return Json(_rp);
        }

        //4.5
        [ActionName("setPassword")]
        [HttpPost]
        public JsonResult<ResetPasswordRp> SetLoginPassword([FromBody] SetLoginPasswordRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetLoginPassword(pRt);
            return Json(_rp);
        }

        //4.6
        [ActionName("updatePassword")]
        [HttpPost]
        public JsonResult<ResetPasswordRp> SetNewLoginPassword([FromBody] SetNewLoginPasswordRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetNewLoginPassword(pRt);
            return Json(_rp);
        }

        //5.1
        [ActionName("encryptPW")]
        [HttpPost]
        public JsonResult<ResetPasswordRp> EncryptPW() {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.EncryptPW();
            return Json(_rp);
        }

        //5.2
        [ActionName("check_app_change")]
        [HttpPost]
        public JsonResult<CheckAppChangeRp> CheckAppChange() {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.CheckAppChange();
            return Json(_rp);
        }

        //4.7
        [ActionName("mobile")]
        [HttpPost]
        public JsonResult<GetPokerPlayerByTelRp> GetPokerPlayerByTel([FromBody] GetPokerPlayerByTelRt pRt, HttpRequestMessage request) {

            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetPokerPlayerByTel(pRt, request);
            return Json(_rp);
        }

        //4.8
        [ActionName("login")]
        [HttpPost]
        public JsonResult<GetPokerLoginAccountRp> GetPokerLoginAccount([FromBody] GetPokerLoginAccountRt pRt, HttpRequestMessage request) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetPokerLoginAccount(pRt, request);
            return Json(_rp);
        }

        //4.9
        [ActionName("switchAccount")]
        [HttpPost]
        public JsonResult<GetPokerSwitchAccountInfoRp> GetPokerSwitchAccountInfo([FromBody] GetPokerSwitchAccountInfoRt pRt, HttpRequestMessage request) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetPokerSwitchAccountInfo(pRt, request);
            return Json(_rp);
        }

        //5.0
        [ActionName("oneTimePassword")]
        [HttpPost]
        public JsonResult<GetOneTimePasswordRp> GetOneTimePassword(HttpRequestMessage request) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetOneTimePassword(request);
            return Json(_rp);
        }
    }
}
