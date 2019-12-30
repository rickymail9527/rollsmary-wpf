using RollsMary.WebAPI.SUN.DomainService.AgentMD;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System;
using System.Web.Http;

namespace RollsMary.WebAPI.SUN.Controllers.V1 {
    public class ApiAgentMDController : ApiSUNControllerBase {
        private IAgentMDService _agentMDService;
        public ApiAgentMDController(IAgentMDService pAgentMDService) {
            _agentMDService = pAgentMDService;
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
        #endregion
        #region 1.1 SetAgentMDInfo
        [HttpPost]
        public IHttpActionResult SetEAgentMDCompInfo(SetEAgentMDCompInfoRt pEAgentMDCompInfoRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            Func<SUNCRMApiResponseBase, SetEAgentMDRp> logic = pRp => {
                return _agentMDService.SetProcessEAgentMD(pEAgentMDCompInfoRt.AgentCodeIn, pEAgentMDCompInfoRt.eAgentMDCompInfoList, null, pEAgentMDCompInfoRt.UpdBy);
            };
            return Json(Execute(null, logic));
        }
        [HttpPost]
        public IHttpActionResult SetEAgentMDOtherInfo(SetEAgentMDOtherInfoRt pEAgentMDOtherInfoRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            Func<SUNCRMApiResponseBase, SetEAgentMDRp> logic = pRp => {
                return _agentMDService.SetProcessEAgentMD(pEAgentMDOtherInfoRt.AgentCodeIn, null, pEAgentMDOtherInfoRt.eAgentMDOtherInfoList, pEAgentMDOtherInfoRt.UpdBy);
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
        #endregion
    }
}
