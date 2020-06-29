using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.DomainService.CreditControl;
using RollsMary.WebAPI.SUN.DomainService.RollsMaryDoc;
using RollsMary.WebAPI.SUN.Models.ApiCreditControl;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using System.Web.Http;

namespace RollsMary.WebAPI.SUN.Controllers.V1 {
    public class ApiCreditControlController : ApiSUNControllerBase {
        private readonly IDocumentService _documentService;
        private readonly ICreditControlService _creditControlService;
        public ApiCreditControlController(ICreditControlService pCreditControlService, IDocumentService pDocumentService) {
            _creditControlService = pCreditControlService;
            _documentService = pDocumentService;
        }

        #region 1.0 GetCreditControlInfo
        [HttpPost]
        public IHttpActionResult GetCreditControlAssetByAgentCodeIn(GetCreditControlAssetByAgentCodeInRt pCreditControlListByStatusRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetCreditControlAssetByAgentCodeInRp rp = new GetCreditControlAssetByAgentCodeInRp();
            Func<SUNCRMApiResponseBase, GetCreditControlAssetByAgentCodeInRp> logic = pRp => {
                GetCreditControlAssetByAgentCodeInRp response = (GetCreditControlAssetByAgentCodeInRp)pRp;
                var result = _creditControlService.GetCreditControlAssetByAgentCodeIn(pCreditControlListByStatusRt.AgentCodeIn, pCreditControlListByStatusRt.Page, pCreditControlListByStatusRt.PageSize);
                response.RecordCount = result.Item1;
                response.Result = result.Item2;
                return response;
            };
            return Json(Execute(rp, logic));
        }

        [HttpPost]
        public IHttpActionResult GetCreditControl(GetCreditControlRt pCreditControlRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetCreditControlRp rp = new GetCreditControlRp();
            Func<SUNCRMApiResponseBase, GetCreditControlRp> logic = pRp => {
                GetCreditControlRp response = (GetCreditControlRp)pRp;
                response.Result = _creditControlService.GetCreditControl(pCreditControlRt.AgentCodeIn);
                response.RecordCount = response.Result.Count();
                return response;
            };
            return Json(Execute(rp, logic));
        }

        [HttpPost]
        public IHttpActionResult GetAgentCreditHistory(GetAgentCreditHistoryRt pCreditControlListByStatusRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetAgentCreditHistoryRp rp = new GetAgentCreditHistoryRp();
            Func<SUNCRMApiResponseBase, GetAgentCreditHistoryRp> logic = pRp => {
                GetAgentCreditHistoryRp response = (GetAgentCreditHistoryRp)pRp;
                var result = _creditControlService.GetAgentCreditHistory(pCreditControlListByStatusRt.AgentCodeIn, pCreditControlListByStatusRt.YearMth, pCreditControlListByStatusRt.Page, pCreditControlListByStatusRt.PageSize);
                response.RecordCount = result.Item1;
                response.Result = result.Item2;
                return response;
            };
            return Json(Execute(rp, logic));
        }

        [HttpPost]
        public IHttpActionResult GetCreditControlContactPastSolution(GetCreditControlContactPastSolutionRt pCreditControlRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetCreditControlContactPastSolutionRp rp = new GetCreditControlContactPastSolutionRp();
            Func<SUNCRMApiResponseBase, GetCreditControlContactPastSolutionRp> logic = pRp => {
                GetCreditControlContactPastSolutionRp response = (GetCreditControlContactPastSolutionRp)pRp;
                response.Result = _creditControlService.GetCreditControlContactPastSolution(pCreditControlRt.AgentCodeIn, pCreditControlRt.IsShowAll);
                response.RecordCount = response.Result.Count();
                return response;
            };
            return Json(Execute(rp, logic));
        }

        [HttpPost]
        public IHttpActionResult GetCreditControlContactPastResponse(GetCreditControlContactPastResponseRt pCreditControlRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetCreditControlContactPastResponseRp rp = new GetCreditControlContactPastResponseRp();
            Func<SUNCRMApiResponseBase, GetCreditControlContactPastResponseRp> logic = pRp => {
                GetCreditControlContactPastResponseRp response = (GetCreditControlContactPastResponseRp)pRp;
                response.Result = _creditControlService.GetCreditControlContactPastResponse(pCreditControlRt.AgentCodeIn, pCreditControlRt.IsShowAll);
                response.RecordCount = response.Result.Count();
                return response;
            };
            return Json(Execute(rp, logic));
        }

        [HttpPost]
        public IHttpActionResult GetCreditControlAgentDocument(GetCreditControlAgentDocumentRt pCreditControlListByStatusRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetCreditControlAgentDocumentRp rp = new GetCreditControlAgentDocumentRp();
            Func<SUNCRMApiResponseBase, GetCreditControlAgentDocumentRp> logic = pRp => {
                GetCreditControlAgentDocumentRp response = (GetCreditControlAgentDocumentRp)pRp;
                var result = _creditControlService.GetCreditControlAgentDocument(pCreditControlListByStatusRt.AgentCodeIn, pCreditControlListByStatusRt.IncludeSubsidiary, pCreditControlListByStatusRt.Status, pCreditControlListByStatusRt.SizeType, pCreditControlListByStatusRt.Page, pCreditControlListByStatusRt.PageSize);
                response.RecordCount = result.Item1;
                response.Result = result.Item2;
                return response;
            };
            return Json(Execute(rp, logic));
        }
        #endregion
        #region 1.1 SetCreditControlInfo
        [HttpPost]
        public IHttpActionResult SetCreditControlAsset(SetCreditControlAssetRt pcreditControlAssetRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetCreditControlAssetRp();
            Func<SUNCRMApiResponseBase, SetCreditControlAssetRp> logic = pRp => {
                SetCreditControlAssetRp response = (SetCreditControlAssetRp)pRp;
                response = _creditControlService.SetCreditControlAsset(pcreditControlAssetRt.CreditControlAssetList, pcreditControlAssetRt.UpdBy);
                return response;
            };
            return Json(Execute(rp, logic));
        }

        public IHttpActionResult SetCreditControl(SetCreditControlRt pcreditControlRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetCreditControlRp();
            Func<SUNCRMApiResponseBase, SetCreditControlRp> logic = pRp => {
                SetCreditControlRp response = (SetCreditControlRp)pRp;
                response = _creditControlService.SetCreditControl(pcreditControlRt.CreditControlList, pcreditControlRt.UpdBy);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public async Task<IHttpActionResult> SetDocuments(SetCreditControlCompDocumentsRt pUploadDocumentsRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            List<FileInfoRt> agentDocList = new List<FileInfoRt>();
            List<FileInfoRt> agentMDDocList = new List<FileInfoRt>();
            foreach (var doc in pUploadDocumentsRt.FileInfoList) {
                if (CreditApplicationDocumentType.TYPE_LIST.Any(t => t.Equals(doc.Type))) {
                    doc.RefTable = ConstantString.EAGENTMD_TABLE_NAME;
                    doc.RefRID = pUploadDocumentsRt.RefRID;
                } else {
                    doc.RefTable = ConstantString.AGENT_TABLE_NAME;
                    doc.RefRID = pUploadDocumentsRt.RefRID;
                }
            }
            SetAgentDocumentsRp rp = new SetAgentDocumentsRp();
            Func<SUNCRMApiResponseBase, Task<SetAgentDocumentsRp>> logic = async pRp => await SetDocumentsAsync(_documentService, ConstantString.DOCUMENT_CAT_AGENTMD, pUploadDocumentsRt, pRp);
            return Json(await ExecuteAsync(rp, logic));
        }
        #endregion
    }
}
