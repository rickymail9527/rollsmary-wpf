using RollsMary.WebAPI.SUN.DomainService.PointApplication;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Models.ApiPointApplication;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using System;
using System.Web.Http;

namespace RollsMary.WebAPI.SUN.Controllers.V1 {
    public class ApiPointApplicationController : ApiSUNControllerBase {
        private readonly IPointApplicationService _pointApplicationService;
        private readonly IAutoMapper _autoMapper;
        public ApiPointApplicationController(IPointApplicationService pPointApplicationService, IAutoMapper pAutoMapper) {
            _pointApplicationService = pPointApplicationService;
            _autoMapper = pAutoMapper;
        }
        #region 1.0 Creation
        [HttpPost]
        public IHttpActionResult CreatePointApplication(SetPointApplicationCreatedRt pPointApplicationCreatedRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _pointApplicationService.CreatePointApplication(pPointApplicationCreatedRt.CreatedBy, pPointApplicationCreatedRt.AgentCodeIn, _autoMapper.Mapper.Map<SetPointApplicationCreatedDtlRt[], PointApplicationDtlDomainRt[]>(pPointApplicationCreatedRt.Dtl), pPointApplicationCreatedRt.AppliedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        #endregion
        #region 1.1 Update
        [HttpPost]
        public IHttpActionResult SetPointApplication(SetPointApplicationRt pPointApplicationRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _pointApplicationService.SetPointApplication(pPointApplicationRt.RowID, pPointApplicationRt.UpdBy, (char)pPointApplicationRt.RecStatus, _autoMapper.Mapper.Map<SetPointApplicationDtlRt[], PointApplicationDtlDomainRt[]>(pPointApplicationRt.Dtl), pPointApplicationRt.AppliedReason, pPointApplicationRt.ExaminedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult ExaminePointApplication(SetPointApplicationExaminedRt pPointApplicationExaminedRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _pointApplicationService.ExaminePointApplication(pPointApplicationExaminedRt.RowID, pPointApplicationExaminedRt.ExaminedBy, (char)pPointApplicationExaminedRt.RecStatus, _autoMapper.Mapper.Map<SetPointApplicationDtlRt[], PointApplicationDtlDomainRt[]>(pPointApplicationExaminedRt.Dtl), pPointApplicationExaminedRt.AppliedReason, pPointApplicationExaminedRt.ExaminedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult CancelPointApplication(SetAgentApplicationCancelledRt pPointApplicationCancelledRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _pointApplicationService.CancelPointApplication(pPointApplicationCancelledRt.RowID, pPointApplicationCancelledRt.UpdBy);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult ResubmitPointApplication(SetPointApplicationResubmittedRt pPointApplicationResubmittedRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _pointApplicationService.ResubmitPointApplication(pPointApplicationResubmittedRt.RowID, pPointApplicationResubmittedRt.ResubmittedBy, _autoMapper.Mapper.Map<SetPointApplicationDtlRt[], PointApplicationDtlDomainRt[]>(pPointApplicationResubmittedRt.Dtl), pPointApplicationResubmittedRt.AppliedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        #endregion
        #region 1.2 Get

        [HttpPost]
        public IHttpActionResult GetPointApplication(GetAgentApplicationRt pPointApplicationRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetPointApplicationRp rp = new GetPointApplicationRp();
            Func<SUNCRMApiResponseBase, GetPointApplicationRp> logic = pRp => {
                GetPointApplicationRp response = (GetPointApplicationRp)pRp;
                response.Result = _pointApplicationService.RetrievePointApplicationBy(pPointApplicationRt.RowID, pPointApplicationRt.UserID);
                return response;
            };
            return Json(Execute(rp, logic));
        }

        [HttpPost]
        public IHttpActionResult GetAgentLatestPointApplication(GetAgentLatestAgentApplicationRt pPointApplicationRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetAgentLatestPointApplicationRp rp = new GetAgentLatestPointApplicationRp();
            Func<SUNCRMApiResponseBase, GetAgentLatestPointApplicationRp> logic = pRp => {
                GetAgentLatestPointApplicationRp response = (GetAgentLatestPointApplicationRp)pRp;
                response.Result = _pointApplicationService.RetrieveAgentLatestPointApplicationBy(pPointApplicationRt.AgentCodeIn);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        #endregion
    }
}
