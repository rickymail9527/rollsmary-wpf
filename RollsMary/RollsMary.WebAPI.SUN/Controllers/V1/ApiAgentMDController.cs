using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.DomainService.AgentMD;
using RollsMary.WebAPI.SUN.DomainService.RollsMaryDoc;
using RollsMary.WebAPI.SUN.Models.ApiAgent;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System;
using System.Threading.Tasks;
using System.Web.Http;

namespace RollsMary.WebAPI.SUN.Controllers.V1 {
    public class ApiAgentMDController : ApiSUNControllerBase {
        private readonly IDocumentService _documentService;
        private readonly IAgentMDService _agentMDService;
        public ApiAgentMDController(IAgentMDService pAgentMDService, IDocumentService pDocumentService) {
            _agentMDService = pAgentMDService;
            _documentService = pDocumentService;
        }

        #region 1.0 GetAgentMDInfo
        [HttpPost]
        public IHttpActionResult GetEAgentMD(GetEAgentMDLstRt pGetEAgentMDLstRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetEAgentMDLstRp rp = new GetEAgentMDLstRp();
            Func<SUNCRMApiResponseBase, GetEAgentMDLstRp> logic = pRp => {
                GetEAgentMDLstRp response = (GetEAgentMDLstRp)pRp;
                response.Result = _agentMDService.RetrieveEAgentMD(pGetEAgentMDLstRt.AgentCodeIn);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult GetEAgentMDCompInfoList([FromBody]GetEAgentMDRelatedInfoRt pEAgentMDRelatedInfoRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            Func<SUNCRMApiResponseBase, GetEAgentMDCompInfoListRp> logic = pRp => {
                return _agentMDService.RetrieveEAgentMDCompInfo(pEAgentMDRelatedInfoRt.AgentCodeIn);
            };
            return Json(Execute(null, logic));
        }
        [HttpPost]
        public IHttpActionResult GetEAgentMDOtherInfoList([FromBody]GetEAgentMDRelatedInfoRt pEAgentMDRelatedInfoRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            Func<SUNCRMApiResponseBase, GetEAgentMDOtherInfoListRp> logic = pRp => {
                return _agentMDService.RetrieveEAgentMDOtherInfo(pEAgentMDRelatedInfoRt.AgentCodeIn);
            };
            return Json(Execute(null, logic));
        }
        [HttpPost]
        public IHttpActionResult GetEAgentMDInfo(GetEAgentMDInfoRt pEAgentMDInfoRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetEAgentMDInfoListRp rp = new GetEAgentMDInfoListRp();
            Func<SUNCRMApiResponseBase, GetEAgentMDInfoListRp> logic = pRp => {
                return _agentMDService.RetrieveEAgentMDInfo(pEAgentMDInfoRt.AgentCodeIn, pEAgentMDInfoRt.IsNew.ToString());
            };
            return Json(Execute(null, logic));
        }
        [HttpPost]
        public IHttpActionResult GetEAgentMDTelList([FromBody]GetEAgentMDTelListRt pEAgentMDTelRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            Func<SUNCRMApiResponseBase, GetEAgentMDTelListRp> logic = pRp => {
                return _agentMDService.RetrieveEAgentMDTelList(pEAgentMDTelRt.RefRID, pEAgentMDTelRt.RecType);
            };
            return Json(Execute(null, logic));
        }
        [HttpPost]
        public IHttpActionResult GetCompDocumentList(GetAgentMDCompDocumentListRt pDocumentsRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetAgentDocumentListRp rp = new GetAgentDocumentListRp();
            Func<SUNCRMApiResponseBase, GetAgentDocumentListRp> logic = pRp => {
                GetAgentDocumentListRp response = (GetAgentDocumentListRp)pRp;
                var result = _agentMDService.RetrieveCompDocumentList(pDocumentsRt.RefRID, pDocumentsRt.TypeList, pDocumentsRt.Page, pDocumentsRt.PageSize);
                response.RecordCount = result.Item1;
                response.Result = result.Item2;
                return response;
            };
            return Json(Execute(rp, logic));
        }
        #endregion
        #region 1.1 SetAgentMDInfo
        [HttpPost]
        public IHttpActionResult SetEAgentMDCompInfo(SetEAgentMDCompInfoRt pEAgentMDCompInfoRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            Func<SUNCRMApiResponseBase, SetEAgentMDRp> logic = pRp => {
                return _agentMDService.SetProcessEAgentMD(pEAgentMDCompInfoRt.AgentCodeIn, pEAgentMDCompInfoRt.eAgentMDCompInfoList, null, null, pEAgentMDCompInfoRt.UpdBy);
            };
            return Json(Execute(null, logic));
        }
        [HttpPost]
        public IHttpActionResult SetEAgentMDOtherInfo(SetEAgentMDOtherInfoRt pEAgentMDOtherInfoRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            Func<SUNCRMApiResponseBase, SetEAgentMDRp> logic = pRp => {
                return _agentMDService.SetProcessEAgentMD(pEAgentMDOtherInfoRt.AgentCodeIn, null, pEAgentMDOtherInfoRt.eAgentMDOtherInfoList, null, pEAgentMDOtherInfoRt.UpdBy);
            };
            return Json(Execute(null, logic));
        }
        [HttpPost]
        public IHttpActionResult SetEAgentMDLoyaltyRating(SetEAgentMDLoyaltyRatingRt pEAgentMDLoyaltyRatingRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            Func<SUNCRMApiResponseBase, SetEAgentMDRp> logic = pRp => {
                return _agentMDService.SetEAgentMDInfoByRefRID(pEAgentMDLoyaltyRatingRt.AgentCodeIn, pEAgentMDLoyaltyRatingRt.LoyaltyRating, null, pEAgentMDLoyaltyRatingRt.UpdBy);
            };
            return Json(Execute(null, logic));
        }
        [HttpPost]
        public IHttpActionResult SetEAgentMDFundSource(SetEAgentMDFundSourceRemarkRt pEAgentMDFundSourceRemarkRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            Func<SUNCRMApiResponseBase, SetEAgentMDRp> logic = pRp => {
                return _agentMDService.SetEAgentMDInfoByRefRID(pEAgentMDFundSourceRemarkRt.AgentCodeIn, null, pEAgentMDFundSourceRemarkRt.FundSourceRemark, pEAgentMDFundSourceRemarkRt.UpdBy);
            };
            return Json(Execute(null, logic));
        }
        [HttpPost]
        public IHttpActionResult SetEAgentMDTel(SetEAgentMDTelRt pEAgentMDTelRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            Func<SUNCRMApiResponseBase, SetEAgentMDRp> logic = pRp => {
                return _agentMDService.SetProcessEAgentMD(pEAgentMDTelRt.AgentCodeIn, null, null, pEAgentMDTelRt.eAgentMDTelList, pEAgentMDTelRt.UpdBy);
            };
            return Json(Execute(null, logic));
        }
        [HttpPost]
        public async Task<IHttpActionResult> SetCompDocuments(SetAgentMDCompDocumentsRt pUploadDocumentsRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            foreach (var doc in pUploadDocumentsRt.FileInfoList) {
                doc.RefTable = ConstantString.AGENTMD_COMP_TABLE_NAME;
                doc.RefRID = pUploadDocumentsRt.RefRID;
            }
            SetAgentDocumentsRp rp = new SetAgentDocumentsRp();
            Func<SUNCRMApiResponseBase, Task<SetAgentDocumentsRp>> logic = async pRp => await SetDocumentsAsync(_documentService, ConstantString.DOCUMENT_CAT_AGENTMD, pUploadDocumentsRt, pRp);
            return Json(await ExecuteAsync(rp, logic));
        }
        #endregion
    }
}
