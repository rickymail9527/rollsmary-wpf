using RollsMary.WebAPI.SUN.DomainService.AgentApplication;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using System;
using System.Web.Http;

namespace RollsMary.WebAPI.SUN.Controllers.V1 {
    public class ApiAgentApplicationController : ApiSUNControllerBase {
        private IAgentApplicationService _agentApplicationService;
        private readonly IAutoMapper _autoMapper;
        public ApiAgentApplicationController(IAgentApplicationService pAgentApplicationService, IAutoMapper pAutoMapper) {
            _agentApplicationService = pAgentApplicationService;
            _autoMapper = pAutoMapper;
        }
        #region 1.2 Get
        [HttpPost]
        public IHttpActionResult GetTotalAgentApplications(GetAgentApplicationTotalByStatusRt pAgentApplicationTotalByStatusRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetAgentApplicationTotalByStatusRp rp = new GetAgentApplicationTotalByStatusRp();
            Func<SUNCRMApiResponseBase, GetAgentApplicationTotalByStatusRp> logic = pRp => {
                GetAgentApplicationTotalByStatusRp response = (GetAgentApplicationTotalByStatusRp)pRp;
                response.Result = _agentApplicationService.RetrieveAgentApplicationTotalByStatus(pAgentApplicationTotalByStatusRt.UserID, pAgentApplicationTotalByStatusRt.SubRecTypes, null, pAgentApplicationTotalByStatusRt.Keywords);
                return response;
            };
            return Json(Execute(rp, logic));
        }

        [HttpPost]
        public IHttpActionResult GetAgentApplicationList(GetAgentApplicationListByStatusRt pAgentApplicationListByStatusRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetAgentApplicationListByStatusRp rp = new GetAgentApplicationListByStatusRp();
            Func<SUNCRMApiResponseBase, GetAgentApplicationListByStatusRp> logic = pRp => {
                GetAgentApplicationListByStatusRp response = (GetAgentApplicationListByStatusRp)pRp;
                var result = _agentApplicationService.RetrieveAgentApplicationListByStatus(pAgentApplicationListByStatusRt.UserID, pAgentApplicationListByStatusRt.SubRecTypes, pAgentApplicationListByStatusRt.RecStatusKeys, pAgentApplicationListByStatusRt.Keywords, pAgentApplicationListByStatusRt.Page, pAgentApplicationListByStatusRt.PageSize);
                response.RecordCount = result.Item1;
                response.Result = result.Item2;
                return response;
            };
            return Json(Execute(rp, logic));
        }
        #endregion
    }
}
