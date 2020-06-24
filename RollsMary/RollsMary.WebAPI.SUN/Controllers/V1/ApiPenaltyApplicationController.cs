using RollsMary.WebAPI.SUN.DomainService.PenaltyApplication;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Models.ApiPenaltyApplication;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using System;
using System.Web.Http;

namespace RollsMary.WebAPI.SUN.Controllers.V1 {
    public class ApiPenaltyApplicationController : ApiSUNControllerBase {
        private readonly IPenaltyApplicationService _penaltyApplicationService;
        private readonly IAutoMapper _autoMapper;
        public ApiPenaltyApplicationController(IPenaltyApplicationService pPenaltyApplicationService, IAutoMapper pAutoMapper) {
            _penaltyApplicationService = pPenaltyApplicationService;
            _autoMapper = pAutoMapper;
        }
        #region 1.0 Creation
        [HttpPost]
        public IHttpActionResult CreatePenaltyApplication(SetPenaltyApplicationCreatedRt pPenaltyApplicationCreatedRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _penaltyApplicationService.CreatePenaltyApplication(pPenaltyApplicationCreatedRt.CreatedBy, pPenaltyApplicationCreatedRt.AgentCodeIn, _autoMapper.Mapper.Map<SetPenaltyApplicationCreatedDtlRt[], PenaltyApplicationDtlDomainRt[]>(pPenaltyApplicationCreatedRt.Dtl), pPenaltyApplicationCreatedRt.AppliedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        #endregion
        #region 1.1 Update
        [HttpPost]
        public IHttpActionResult SetPenaltyApplication(SetPenaltyApplicationRt pPenaltyApplicationRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _penaltyApplicationService.SetPenaltyApplication(pPenaltyApplicationRt.RowID, pPenaltyApplicationRt.UpdBy, (char)pPenaltyApplicationRt.RecStatus, _autoMapper.Mapper.Map<SetPenaltyApplicationDtlRt[], PenaltyApplicationDtlDomainRt[]>(pPenaltyApplicationRt.Dtl), pPenaltyApplicationRt.AppliedReason, pPenaltyApplicationRt.ExaminedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult ExaminePenaltyApplication(SetPenaltyApplicationExaminedRt pPenaltyApplicationExaminedRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _penaltyApplicationService.ExaminePenaltyApplication(pPenaltyApplicationExaminedRt.RowID, pPenaltyApplicationExaminedRt.ExaminedBy, (char)pPenaltyApplicationExaminedRt.RecStatus, _autoMapper.Mapper.Map<SetPenaltyApplicationDtlRt[], PenaltyApplicationDtlDomainRt[]>(pPenaltyApplicationExaminedRt.Dtl), pPenaltyApplicationExaminedRt.AppliedReason, pPenaltyApplicationExaminedRt.ExaminedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult CancelPenaltyApplication(SetAgentApplicationCancelledRt pPenaltyApplicationCancelledRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _penaltyApplicationService.CancelPenaltyApplication(pPenaltyApplicationCancelledRt.RowID, pPenaltyApplicationCancelledRt.UpdBy);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult ResubmitPenaltyApplication(SetPenaltyApplicationResubmittedRt pPenaltyApplicationResubmittedRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _penaltyApplicationService.ResubmitPenaltyApplication(pPenaltyApplicationResubmittedRt.RowID, pPenaltyApplicationResubmittedRt.ResubmittedBy, _autoMapper.Mapper.Map<SetPenaltyApplicationDtlRt[], PenaltyApplicationDtlDomainRt[]>(pPenaltyApplicationResubmittedRt.Dtl), pPenaltyApplicationResubmittedRt.AppliedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        #endregion
        #region 1.2 Get
        [HttpPost]
        public IHttpActionResult GetPenaltyApplication(GetAgentApplicationRt pPenaltyApplicationRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetPenaltyApplicationRp rp = new GetPenaltyApplicationRp();
            Func<SUNCRMApiResponseBase, GetPenaltyApplicationRp> logic = pRp => {
                GetPenaltyApplicationRp response = (GetPenaltyApplicationRp)pRp;
                response.Result = _penaltyApplicationService.RetrievePenaltyApplicationBy(pPenaltyApplicationRt.RowID, pPenaltyApplicationRt.UserID);
                return response;
            };
            return Json(Execute(rp, logic));
        }

        [HttpPost]
        public IHttpActionResult GetPenaltyApplicationPreloadData(GetReturnedCommissionAndPenaltyApplicationPreloadDataRt pPenaltyApplicationRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetReturnedCommissionAndPenaltyApplicationPreloadDataRp rp = new GetReturnedCommissionAndPenaltyApplicationPreloadDataRp();
            Func<SUNCRMApiResponseBase, GetReturnedCommissionAndPenaltyApplicationPreloadDataRp> logic = pRp => {
                GetReturnedCommissionAndPenaltyApplicationPreloadDataRp response = (GetReturnedCommissionAndPenaltyApplicationPreloadDataRp)pRp;
                response.Result = _penaltyApplicationService.RetrievePenaltyApplicationPreloadDataBy(pPenaltyApplicationRt.AgentCodeIn);
                return response;
            };
            return Json(Execute(rp, logic));
        }

        [HttpPost]
        public IHttpActionResult GetAgentLatestPenaltyApplication(GetAgentLatestAgentApplicationRt pPenaltyApplicationRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetAgentLatestPenaltyApplicationRp rp = new GetAgentLatestPenaltyApplicationRp();
            Func<SUNCRMApiResponseBase, GetAgentLatestPenaltyApplicationRp> logic = pRp => {
                GetAgentLatestPenaltyApplicationRp response = (GetAgentLatestPenaltyApplicationRp)pRp;
                response.Result = _penaltyApplicationService.RetrieveAgentLatestPenaltyApplicationBy(pPenaltyApplicationRt.AgentCodeIn);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        #endregion
    }
}
