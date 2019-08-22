using RollsMary.WebAPI.SUN.DomainService.Agent;
using RollsMary.WebAPI.SUN.Models.ApiAgent;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using RollsMary.WebAPI.SUN.Models.FileDownload;
using System;
using System.IO;
using System.Threading.Tasks;
using System.Web.Http;

namespace RollsMary.WebAPI.SUN.Controllers.V1
{
    public class ApiAgentController : ApiSUNControllerBase
    {
        private IAgentService _agentService;
        public ApiAgentController(IAgentService pAgentService)
        {
            _agentService = pAgentService;
        }

        #region 1.0 Get
        [HttpPost]
        public IHttpActionResult GetAgentAchievementSummary(GetAgentRt pGetAgentRt)
        {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetAgentAchievementSummaryRp rp = new GetAgentAchievementSummaryRp();
            Func<SUNCRMApiResponseBase, GetAgentAchievementSummaryRp> logic = pRp =>
            {
                GetAgentAchievementSummaryRp response = (GetAgentAchievementSummaryRp)pRp;
                response.Result = _agentService.RetrieveAgentAchievementSummary(pGetAgentRt.AgentCodeIn);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult GetAgentCreditSummary(GetAgentRt pGetAgentRt)
        {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetAgentCreditSummaryRp rp = new GetAgentCreditSummaryRp();
            Func<SUNCRMApiResponseBase, GetAgentCreditSummaryRp> logic = pRp =>
            {
                GetAgentCreditSummaryRp response = (GetAgentCreditSummaryRp)pRp;
                response.Result = _agentService.RetrieveAgentCreditSummary(pGetAgentRt.AgentCodeIn);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult GetAgentDocumentList(GetAgentDocumentListRt pAgentDocumentsRt)
        {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetAgentDocumentListRp rp = new GetAgentDocumentListRp();
            Func<SUNCRMApiResponseBase, GetAgentDocumentListRp> logic = pRp =>
            {
                GetAgentDocumentListRp response = (GetAgentDocumentListRp)pRp;
                var result = _agentService.RetrieveEAgentDocumentList(pAgentDocumentsRt.AgentRowID, pAgentDocumentsRt.TypeList, pAgentDocumentsRt.Page, pAgentDocumentsRt.PageSize);
                response.RecordCount = result.Item1;
                response.Result = result.Item2;
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult DownloadAgentDocument(DownloadAgentDocumentRt pDownloadAgentDocumentRt)
        {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var result = _agentService.GetDocumentFileDataBy(pDownloadAgentDocumentRt.RowID, pDownloadAgentDocumentRt.AgentRowID);
            if (result == null)
                return ReplyFileNotExistMsg();
            else
            {
                var dataStream = new MemoryStream(result.wFileData.ToArray());
                return new FileDownloadResult(dataStream, Request, result.wDocName);
            }
        }
        #endregion
        #region 1.1 Set
        [HttpPost]
        public async Task<IHttpActionResult> SetDocuments(SetDocumentsRt uploadDocumentsRt)
        {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            Func<SUNCRMApiResponseBase, Task<SetAgentDocumentsRp>> logic = async pRp => await SetDocumentsAsync(uploadDocumentsRt, pRp);
            return Json(await ExecuteAsync(null, logic));
        }
        private async Task<SetAgentDocumentsRp> SetDocumentsAsync(SetDocumentsRt uploadDocumentsRt, SUNCRMApiResponseBase pRp)
        {
            return await _agentService.ManageDocuments(uploadDocumentsRt.AgentRowID, uploadDocumentsRt.FileList, uploadDocumentsRt.RowIDList, uploadDocumentsRt.TypeList, uploadDocumentsRt.DescList, uploadDocumentsRt.RecordStatusList, uploadDocumentsRt.UpdBy)
                                            .ContinueWith(r => {
                                                SetAgentDocumentsRp response = new SetAgentDocumentsRp();
                                                response.DocumentResult = r.Result;
                                                return response;
                                            });
        }
        #endregion
    }
}
