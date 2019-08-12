using RollsMary.WebAPI.SUN.DomainService.Agent;
using RollsMary.WebAPI.SUN.Models.ApiAgent;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System;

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
        #endregion
    }
}
