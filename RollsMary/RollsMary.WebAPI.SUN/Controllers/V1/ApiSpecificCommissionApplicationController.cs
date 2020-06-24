using RollsMary.WebAPI.SUN.DomainService.SpecificCommissionApplication;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Models.ApiSpecificCommissionApplication;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using System;
using System.Web.Http;

namespace RollsMary.WebAPI.SUN.Controllers.V1 {
    public class ApiSpecificCommissionApplicationController : ApiSUNControllerBase {
        private readonly ISpecificCommissionApplicationService _specificCommissionApplicationService;
        private readonly IAutoMapper _autoMapper;
        public ApiSpecificCommissionApplicationController(ISpecificCommissionApplicationService pSpecificCommissionApplicationService, IAutoMapper pAutoMapper) {
            _specificCommissionApplicationService = pSpecificCommissionApplicationService;
            _autoMapper = pAutoMapper;
        }
        #region 1.0 Creation
        [HttpPost]
        public IHttpActionResult CreateSpecificCommissionApplication(SetSpecificCommissionApplicationCreatedRt pSpecificCommissionApplicationCreatedRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _specificCommissionApplicationService.CreateSpecificCommissionApplication(pSpecificCommissionApplicationCreatedRt.CreatedBy, pSpecificCommissionApplicationCreatedRt.AgentCodeIn, _autoMapper.Mapper.Map<SetSpecificCommissionApplicationCreatedDtlRt[], SpecificCommissionApplicationDtlDomainRt[]>(pSpecificCommissionApplicationCreatedRt.Dtl), pSpecificCommissionApplicationCreatedRt.AppliedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        #endregion
        #region 1.1 Update
        [HttpPost]
        public IHttpActionResult SetSpecificCommissionApplication(SetSpecificCommissionApplicationRt pSpecificCommissionApplicationRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _specificCommissionApplicationService.SetSpecificCommissionApplication(pSpecificCommissionApplicationRt.RowID, pSpecificCommissionApplicationRt.UpdBy, (char)pSpecificCommissionApplicationRt.RecStatus, _autoMapper.Mapper.Map<SetSpecificCommissionApplicationDtlRt[], SpecificCommissionApplicationDtlDomainRt[]>(pSpecificCommissionApplicationRt.Dtl), pSpecificCommissionApplicationRt.AppliedReason, pSpecificCommissionApplicationRt.ExaminedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult ExamineSpecificCommissionApplication(SetSpecificCommissionApplicationExaminedRt pSpecificCommissionApplicationExaminedRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _specificCommissionApplicationService.ExamineSpecificCommissionApplication(pSpecificCommissionApplicationExaminedRt.RowID, pSpecificCommissionApplicationExaminedRt.ExaminedBy, (char)pSpecificCommissionApplicationExaminedRt.RecStatus, _autoMapper.Mapper.Map<SetSpecificCommissionApplicationDtlRt[], SpecificCommissionApplicationDtlDomainRt[]>(pSpecificCommissionApplicationExaminedRt.Dtl), pSpecificCommissionApplicationExaminedRt.AppliedReason, pSpecificCommissionApplicationExaminedRt.ExaminedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult CancelSpecificCommissionApplication(SetAgentApplicationCancelledRt pSpecificCommissionApplicationCancelledRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _specificCommissionApplicationService.CancelSpecificCommissionApplication(pSpecificCommissionApplicationCancelledRt.RowID, pSpecificCommissionApplicationCancelledRt.UpdBy);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult ResubmitSpecificCommissionApplication(SetSpecificCommissionApplicationResubmittedRt pSpecificCommissionApplicationResubmittedRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _specificCommissionApplicationService.ResubmitSpecificCommissionApplication(pSpecificCommissionApplicationResubmittedRt.RowID, pSpecificCommissionApplicationResubmittedRt.ResubmittedBy, _autoMapper.Mapper.Map<SetSpecificCommissionApplicationDtlRt[], SpecificCommissionApplicationDtlDomainRt[]>(pSpecificCommissionApplicationResubmittedRt.Dtl), pSpecificCommissionApplicationResubmittedRt.AppliedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        #endregion
        #region 1.2 Get
        [HttpPost]
        public IHttpActionResult GetSpecificCommissionApplication(GetAgentApplicationRt pSpecificCommissionApplicationRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetSpecificCommissionApplicationRp rp = new GetSpecificCommissionApplicationRp();
            Func<SUNCRMApiResponseBase, GetSpecificCommissionApplicationRp> logic = pRp => {
                GetSpecificCommissionApplicationRp response = (GetSpecificCommissionApplicationRp)pRp;
                response.Result = _specificCommissionApplicationService.RetrieveSpecificCommissionApplicationBy(pSpecificCommissionApplicationRt.RowID, pSpecificCommissionApplicationRt.UserID);
                return response;
            };
            return Json(Execute(rp, logic));
        }

        [HttpPost]
        public IHttpActionResult GetAgentLatestSpecificCommissionApplication(GetAgentLatestAgentApplicationRt pSpecificCommissionApplicationRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetAgentLatestSpecificCommissionApplicationRp rp = new GetAgentLatestSpecificCommissionApplicationRp();
            Func<SUNCRMApiResponseBase, GetAgentLatestSpecificCommissionApplicationRp> logic = pRp => {
                GetAgentLatestSpecificCommissionApplicationRp response = (GetAgentLatestSpecificCommissionApplicationRp)pRp;
                response.Result = _specificCommissionApplicationService.RetrieveAgentLatestSpecificCommissionApplicationBy(pSpecificCommissionApplicationRt.AgentCodeIn);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        #endregion
    }
}
