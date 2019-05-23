using RollsMary.WebAPI.POKER.Info;
using RollsMary.WebAPI.POKER.Models;
using RollsMary.WebAPI.POKER.Models.RequestModels;
using RollsMary.WebAPI.POKER.Models.ResponseModels;
using System.Collections.Generic;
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

        //1.4 GetPokerTranLst
        [ActionName("get_poker_tran_lst")]
        [HttpPost]
        public JsonResult<GetPokerTranLstRp> GetPokerTranLst([FromBody] GetPokerTranLstRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetPokerTranLst(pRt);

            return Json(_rp);
        }

        //1.5 GetPokerTranAgentLst
        [ActionName("get_poker_tran_agent_lst")]
        [HttpPost]
        public JsonResult<GetPokerTranAgentLstRp> GetPokerTranAgentLst([FromBody] GetPokerTranAgentLstRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetPokerTranAgentLst(pRt);

            return Json(_rp);
        }


        //1.6 GetPokerTranDtl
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


        //1.8 SetProcessPokerTran
        [ActionName("set_process_poker_tran")]
        [HttpPost]
        public ResponseBaseModel SetProcessPokerTran([FromBody] SetProcessPokerTranPokerRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetProcessPokerTran(pRt);

            return _rp;
        }

        //1.9 SetPokerTran
        [ActionName("set_poker_tran")]
        [HttpPost]
        public ResponseBaseModel SetPokerTran([FromBody] SetProcessPokerTranPokerRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetPokerTran(pRt);

            return _rp;
        }

        //2.0 GenInsuranceRatio
        [ActionName("gen_insurance_ratio")]
        [HttpPost]
        public JsonResult<GenInsuranceRationRp> GenInsuranceRatio([FromBody] GenInsuranceRationRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GenInsuranceRatio(pRt);

            return Json(_rp);
        }

        //2.1 SetPokerSettlement
        [ActionName("set_poker_tran_settlement")]
        [HttpPost]
        public ResponseBaseModel SetPokerSettlement([FromBody] SetPokerSettlementRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            //pRt.ActionType = 'F';
            var _rp = _dao.SetPokerSettlement(pRt);

            return _rp;
        }

        //2.2 SetPokerTranAgentLeave
        [ActionName("set_poker_tran_agent_leave")]
        [HttpPost]
        public ResponseBaseModel SetPokerTranAgentLeave([FromBody] SetPokerSettlementRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            //pRt.ActionType = 'L';
            var _rp = _dao.SetPokerSettlement(pRt);

            return _rp;
        }

        //2.3 SetPokerInsRatio  --ON HOLD
        [ActionName("set_poker_ins_ratio")]
        [HttpPost]
        public ResponseBaseModel SetPokerInsRatio([FromBody] SetPokerInsRatioRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetPokerInsRatio(pRt);

            return _rp;
        }

        //2.4 GetPokerInsTranDtl
        [ActionName("get_poker_ins_tran_dtl")]
        [HttpPost]
        public GetPokerInsTranDtlRp GetPokerInsTranDtl([FromBody] GetPokerInsTranDtlRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetPokerInsTranDtl(pRt);

            return _rp;
        }

        //2.5 GetPokerInsTranEdit
        [ActionName("get_poker_ins_tran_edit")]
        [HttpPost]
        public GetPokerInsTranEditRp GetPokerInsTranDtl([FromBody] GetPokerInsTranEditRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetPokerInsTranEdit(pRt);

            return _rp;
        }

        //2.6 GetPokerEnd
        [ActionName("get_poker_end")]
        [HttpPost]
        public GetPokerEndRp GetPokerEnd([FromBody] GetPokerEndRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetPokerEnd(pRt);

            return _rp;
        }

        //2.7 SetPokerInsTranDtl
        [ActionName("set_poker_ins_tran_dtl")]
        [HttpPost]
        public ResponseBaseModel SetPokerInsTranDtl([FromBody] SetPokerInsTranDtlRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetPokerInsTranDtl(pRt);

            return _rp;
        }

        //2.8 SetPokerAgentAddCapitalRequest
        [ActionName("set_poker_add_capital_request")]
        [HttpPost]
        public ResponseBaseModel SetPokerAddCapitalRequest([FromBody] SetPokerAddCapitalRequestRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetPokerAddCapitalRequest(pRt);

            return _rp;
        }

        //2.9 SetPokerInsuranceSettlement
        [ActionName("set_poker_insurance_settlement")]
        [HttpPost]
        public ResponseBaseModel SetPokerInsuranceSettlement([FromBody] SetPokerSettlementRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            pRt.ActionType = 'S';
            var _rp = _dao.SetPokerSettlement(pRt);

            return _rp;
        }

        //3.0 SetProcessPokerTranAgent
        [ActionName("set_process_poker_tran_agent")]
        [HttpPost]
        public ResponseBaseModel SetProcessPokerTranAgent([FromBody] SetProcessPokerTranAgentRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetProcessPokerTranAgent(pRt);

            return _rp;
        }

        //3.9 SetPokerInsuranceSettlement
        [ActionName("get_poker_player_summary")]
        [HttpPost]
        public JsonResult<List<GetPokerPlayerSummaryRp>> GetPokerPlayerSummary([FromBody] GetPokerPlayerSummaryRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetPokerPlayerSummary(pRt);

            return Json(_rp);
        }

    }
}
