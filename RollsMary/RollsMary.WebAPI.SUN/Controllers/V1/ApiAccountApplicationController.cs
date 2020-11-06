using RollsMary.WebAPI.SUN.DomainService.AccountApplication;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Models.ApiAccountApplication;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using System;
using System.Web.Http;

namespace RollsMary.WebAPI.SUN.Controllers.V1 {
    public class ApiAccountApplicationController : ApiSUNControllerBase {
        private readonly IAccountApplicationService _accountApplicationService;
        private readonly IAutoMapper _autoMapper;
        public ApiAccountApplicationController(IAccountApplicationService pAccountApplicationService, IAutoMapper pAutoMapper) {
            _accountApplicationService = pAccountApplicationService;
            _autoMapper = pAutoMapper;
        }
        #region 1.0 Creation
        [HttpPost]
        public IHttpActionResult CreateAccountApplication(SetAccountApplicationCreatedRt pAccountApplicationCreatedRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _accountApplicationService.CreateAccountApplication(pAccountApplicationCreatedRt.CreatedBy, pAccountApplicationCreatedRt.AgentCodeIn, _autoMapper.Mapper.Map<SetAccountApplicationCreatedDtlRt[], AccountApplicationDtlDomainRt[]>(pAccountApplicationCreatedRt.Dtl), pAccountApplicationCreatedRt.AppliedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        #endregion
        #region 1.1 Update
        [HttpPost]
        public IHttpActionResult SetAccountApplication(SetAccountApplicationRt pAccountApplicationRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _accountApplicationService.SetAccountApplication(pAccountApplicationRt.RowID, pAccountApplicationRt.UpdBy, (char)pAccountApplicationRt.RecStatus, _autoMapper.Mapper.Map<SetAccountApplicationDtlRt[], AccountApplicationDtlDomainRt[]>(pAccountApplicationRt.Dtl), pAccountApplicationRt.AppliedReason, pAccountApplicationRt.ExaminedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult ExamineAccountApplication(SetAccountApplicationExaminedRt pAccountApplicationExaminedRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _accountApplicationService.ExamineAccountApplication(pAccountApplicationExaminedRt.RowID, pAccountApplicationExaminedRt.ExaminedBy, (char)pAccountApplicationExaminedRt.RecStatus, _autoMapper.Mapper.Map<SetAccountApplicationDtlRt[], AccountApplicationDtlDomainRt[]>(pAccountApplicationExaminedRt.Dtl), pAccountApplicationExaminedRt.AppliedReason, pAccountApplicationExaminedRt.ExaminedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult CancelAccountApplication(SetAgentApplicationCancelledRt pAccountApplicationCancelledRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _accountApplicationService.CancelAccountApplication(pAccountApplicationCancelledRt.RowID, pAccountApplicationCancelledRt.UpdBy);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult ResubmitAccountApplication(SetAccountApplicationResubmittedRt pAccountApplicationResubmittedRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _accountApplicationService.ResubmitAccountApplication(pAccountApplicationResubmittedRt.RowID, pAccountApplicationResubmittedRt.ResubmittedBy, _autoMapper.Mapper.Map<SetAccountApplicationDtlRt[], AccountApplicationDtlDomainRt[]>(pAccountApplicationResubmittedRt.Dtl), pAccountApplicationResubmittedRt.AppliedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        #endregion
        #region 1.2 Get

        [HttpPost]
        public IHttpActionResult GetAccountApplication(GetAgentApplicationRt pAccountApplicationRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetAccountApplicationRp rp = new GetAccountApplicationRp();
            Func<SUNCRMApiResponseBase, GetAccountApplicationRp> logic = pRp => {
                GetAccountApplicationRp response = (GetAccountApplicationRp)pRp;
                response.Result = _accountApplicationService.RetrieveAccountApplicationBy(pAccountApplicationRt.RowID, pAccountApplicationRt.UserID);
                return response;
            };
            return Json(Execute(rp, logic));
        }

        [HttpPost]
        public IHttpActionResult GetAgentLatestAccountApplication(GetAgentLatestAgentApplicationRt pAccountApplicationRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetAgentLatestAccountApplicationRp rp = new GetAgentLatestAccountApplicationRp();
            Func<SUNCRMApiResponseBase, GetAgentLatestAccountApplicationRp> logic = pRp => {
                GetAgentLatestAccountApplicationRp response = (GetAgentLatestAccountApplicationRp)pRp;
                response.Result = _accountApplicationService.RetrieveAgentLatestAccountApplicationBy(pAccountApplicationRt.AgentCodeIn);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        #endregion
    }
}
