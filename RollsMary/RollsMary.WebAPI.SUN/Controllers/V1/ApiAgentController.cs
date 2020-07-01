using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.DomainService.Agent;
using RollsMary.WebAPI.SUN.DomainService.RollsMaryDoc;
using RollsMary.WebAPI.SUN.Models.ApiAgent;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System;
using System.Threading.Tasks;
using System.Web.Http;

namespace RollsMary.WebAPI.SUN.Controllers.V1 {
    public class ApiAgentController : ApiSUNControllerBase {
        private readonly IAgentService _agentService;
        private readonly IDocumentService _documentService;
        public ApiAgentController(IAgentService pAgentService, IDocumentService pDocumentService) {
            _agentService = pAgentService;
            _documentService = pDocumentService;
        }

        #region 1.0 Get
        [HttpPost]
        public IHttpActionResult GetAgentAchievementSummary(GetAgentRt pGetAgentRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetAgentAchievementSummaryRp rp = new GetAgentAchievementSummaryRp();
            Func<SUNCRMApiResponseBase, GetAgentAchievementSummaryRp> logic = pRp => {
                GetAgentAchievementSummaryRp response = (GetAgentAchievementSummaryRp)pRp;
                response.Result = _agentService.RetrieveAgentAchievementSummary(pGetAgentRt.AgentCodeIn);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult GetAgentCreditSummary(GetAgentRt pGetAgentRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetAgentCreditSummaryRp rp = new GetAgentCreditSummaryRp();
            Func<SUNCRMApiResponseBase, GetAgentCreditSummaryRp> logic = pRp => {
                GetAgentCreditSummaryRp response = (GetAgentCreditSummaryRp)pRp;
                response.Result = _agentService.RetrieveAgentCreditSummary(pGetAgentRt.AgentCodeIn);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult GetAgentDocumentList(GetAgentDocumentListRt pAgentDocumentsRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetAgentDocumentListRp rp = new GetAgentDocumentListRp();
            Func<SUNCRMApiResponseBase, GetAgentDocumentListRp> logic = pRp => {
                GetAgentDocumentListRp response = (GetAgentDocumentListRp)pRp;
                var result = _agentService.RetrieveEAgentDocumentList(pAgentDocumentsRt.AgentRowID, pAgentDocumentsRt.TypeList, pAgentDocumentsRt.Page, pAgentDocumentsRt.PageSize);
                response.RecordCount = result.Item1;
                response.Result = result.Item2;
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult GetAgentOtherContactsList([FromBody]GetAgentOtherContactsListRt pAgentOtherContactsRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            Func<SUNCRMApiResponseBase, GetAgentOtherContactsListRp> logic = pRp => {
                return _agentService.RetrieveAgentOtherContactsList(pAgentOtherContactsRt.AgentCodeIn);
            };
            return Json(Execute(null, logic));
        }
        #endregion
        #region 1.1 Set
        [HttpPost]
        public async Task<IHttpActionResult> SetDocuments(SetAgentDocumentsRt pUploadDocumentsRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            foreach (var doc in pUploadDocumentsRt.FileInfoList) {
                doc.RefTable = ConstantString.AGENT_TABLE_NAME;
                doc.RefRID = pUploadDocumentsRt.AgentRowID;
            }
            SetAgentDocumentsRp rp = new SetAgentDocumentsRp();
            Func<SUNCRMApiResponseBase, Task<SetAgentDocumentsRp>> logic = async pRp => await SetDocumentsAsync(_documentService, ConstantString.DOCUMENT_CAT_AGENTMD, pUploadDocumentsRt, pRp);
            return Json(await ExecuteAsync(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult SetAgentOtherContacts(SetAgentOtherContactsListRt pAgentOtherContactsRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            Func<SUNCRMApiResponseBase, SetAgentOtherContactsRp> logic = pRp => {
                var result = _agentService.SetAgentOtherContacts(pAgentOtherContactsRt.AgentCodeIn, pAgentOtherContactsRt.AgentOtherContactsList, pAgentOtherContactsRt.UpdBy);
                if (result == null) {
                    return new SetAgentOtherContactsRp() {
                        wCode = ERR_CODE_NO_RECORD_UPDATE,
                        wMessage = "No record to be updated since all records don't have valid country codes."
                    };
                } else {
                    return result;
                }
            };
            return Json(Execute(null, logic));
        }
        #endregion
    }
}
