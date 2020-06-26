using RollsMary.WebAPI.SUN.DomainService.ReturnedCommissionApplication;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Models.ApiReturnedCommissionApplication;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using System;
using System.Web.Http;

namespace RollsMary.WebAPI.SUN.Controllers.V1 {
    public class ApiReturnedCommissionApplicationController : ApiSUNControllerBase {
        private readonly IReturnedCommissionApplicationService _returnedCommissionApplicationService;
        private readonly IAutoMapper _autoMapper;
        public ApiReturnedCommissionApplicationController(IReturnedCommissionApplicationService pReturnedCommissionApplicationService, IAutoMapper pAutoMapper) {
            _returnedCommissionApplicationService = pReturnedCommissionApplicationService;
            _autoMapper = pAutoMapper;
        }
        #region 1.0 Creation
        [HttpPost]
        public IHttpActionResult CreateReturnedCommissionApplication(SetReturnedCommissionApplicationCreatedRt pReturnedCommissionApplicationCreatedRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _returnedCommissionApplicationService.CreateReturnedCommissionApplication(pReturnedCommissionApplicationCreatedRt.CreatedBy, pReturnedCommissionApplicationCreatedRt.AgentCodeIn, _autoMapper.Mapper.Map<SetReturnedCommissionApplicationCreatedDtlRt[], ReturnedCommissionApplicationDtlDomainRt[]>(pReturnedCommissionApplicationCreatedRt.Dtl), pReturnedCommissionApplicationCreatedRt.AppliedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        #endregion
        #region 1.1 Update
        [HttpPost]
        public IHttpActionResult SetReturnedCommissionApplication(SetReturnedCommissionApplicationRt pReturnedCommissionApplicationRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _returnedCommissionApplicationService.SetReturnedCommissionApplication(pReturnedCommissionApplicationRt.RowID, pReturnedCommissionApplicationRt.UpdBy, (char)pReturnedCommissionApplicationRt.RecStatus, _autoMapper.Mapper.Map<SetReturnedCommissionApplicationDtlRt[], ReturnedCommissionApplicationDtlDomainRt[]>(pReturnedCommissionApplicationRt.Dtl), pReturnedCommissionApplicationRt.AppliedReason, pReturnedCommissionApplicationRt.ExaminedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult ExamineReturnedCommissionApplication(SetReturnedCommissionApplicationExaminedRt pReturnedCommissionApplicationExaminedRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _returnedCommissionApplicationService.ExamineReturnedCommissionApplication(pReturnedCommissionApplicationExaminedRt.RowID, pReturnedCommissionApplicationExaminedRt.ExaminedBy, (char)pReturnedCommissionApplicationExaminedRt.RecStatus, _autoMapper.Mapper.Map<SetReturnedCommissionApplicationDtlRt[], ReturnedCommissionApplicationDtlDomainRt[]>(pReturnedCommissionApplicationExaminedRt.Dtl), pReturnedCommissionApplicationExaminedRt.AppliedReason, pReturnedCommissionApplicationExaminedRt.ExaminedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult CancelReturnedCommissionApplication(SetAgentApplicationCancelledRt pReturnedCommissionApplicationCancelledRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _returnedCommissionApplicationService.CancelReturnedCommissionApplication(pReturnedCommissionApplicationCancelledRt.RowID, pReturnedCommissionApplicationCancelledRt.UpdBy);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult ResubmitReturnedCommissionApplication(SetReturnedCommissionApplicationResubmittedRt pReturnedCommissionApplicationResubmittedRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _returnedCommissionApplicationService.ResubmitReturnedCommissionApplication(pReturnedCommissionApplicationResubmittedRt.RowID, pReturnedCommissionApplicationResubmittedRt.ResubmittedBy, _autoMapper.Mapper.Map<SetReturnedCommissionApplicationDtlRt[], ReturnedCommissionApplicationDtlDomainRt[]>(pReturnedCommissionApplicationResubmittedRt.Dtl), pReturnedCommissionApplicationResubmittedRt.AppliedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        #endregion
        #region 1.2 Get
        [HttpPost]
        public IHttpActionResult GetReturnedCommissionApplication(GetAgentApplicationRt pReturnedCommissionApplicationRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetReturnedCommissionApplicationRp rp = new GetReturnedCommissionApplicationRp();
            Func<SUNCRMApiResponseBase, GetReturnedCommissionApplicationRp> logic = pRp => {
                GetReturnedCommissionApplicationRp response = (GetReturnedCommissionApplicationRp)pRp;
                response.Result = _returnedCommissionApplicationService.RetrieveReturnedCommissionApplicationBy(pReturnedCommissionApplicationRt.RowID, pReturnedCommissionApplicationRt.UserID);
                return response;
            };
            return Json(Execute(rp, logic));
        }

        [HttpPost]
        public IHttpActionResult GetReturnedCommissionApplicationPreloadData(GetReturnedCommissionAndPenaltyApplicationPreloadDataRt pReturnedCommissionApplicationRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetReturnedCommissionAndPenaltyApplicationPreloadDataRp rp = new GetReturnedCommissionAndPenaltyApplicationPreloadDataRp();
            Func<SUNCRMApiResponseBase, GetReturnedCommissionAndPenaltyApplicationPreloadDataRp> logic = pRp => {
                GetReturnedCommissionAndPenaltyApplicationPreloadDataRp response = (GetReturnedCommissionAndPenaltyApplicationPreloadDataRp)pRp;
                response.Result = _returnedCommissionApplicationService.RetrieveReturnedCommissionApplicationPreloadDataBy(pReturnedCommissionApplicationRt.AgentCodeIn);
                return response;
            };
            return Json(Execute(rp, logic));
        }

        [HttpPost]
        public IHttpActionResult GetAgentLatestReturnedCommissionApplication(GetAgentLatestAgentApplicationRt pReturnedCommissionApplicationRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetAgentLatestReturnedCommissionApplicationRp rp = new GetAgentLatestReturnedCommissionApplicationRp();
            Func<SUNCRMApiResponseBase, GetAgentLatestReturnedCommissionApplicationRp> logic = pRp => {
                GetAgentLatestReturnedCommissionApplicationRp response = (GetAgentLatestReturnedCommissionApplicationRp)pRp;
                response.Result = _returnedCommissionApplicationService.RetrieveAgentLatestReturnedCommissionApplicationBy(pReturnedCommissionApplicationRt.AgentCodeIn);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        #endregion
    }
}
