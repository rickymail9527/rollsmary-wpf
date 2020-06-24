using RollsMary.WebAPI.SUN.DomainService.ShareApplication;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Models.ApiShareApplication;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using System;
using System.Web.Http;

namespace RollsMary.WebAPI.SUN.Controllers.V1 {
    public class ApiShareApplicationController : ApiSUNControllerBase {
        private IShareApplicationService _shareApplicationService;
        private readonly IAutoMapper _autoMapper;
        public ApiShareApplicationController(IShareApplicationService pShareApplicationService, IAutoMapper pAutoMapper) {
            _shareApplicationService = pShareApplicationService;
            _autoMapper = pAutoMapper;
        }
        #region 1.0 Creation
        [HttpPost]
        public IHttpActionResult CreateShareApplication(SetShareApplicationCreatedRt pShareApplicationCreatedRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _shareApplicationService.CreateShareApplication(pShareApplicationCreatedRt.CreatedBy, pShareApplicationCreatedRt.AgentCodeIn, _autoMapper.Mapper.Map<SetShareApplicationCreatedDtlRt[], ShareApplicationDtlDomainRt[]>(pShareApplicationCreatedRt.Dtl), pShareApplicationCreatedRt.AppliedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        #endregion
        #region 1.1 Update
        [HttpPost]
        public IHttpActionResult SetShareApplication(SetShareApplicationRt pShareApplicationRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _shareApplicationService.SetShareApplication(pShareApplicationRt.RowID, pShareApplicationRt.UpdBy, (char)pShareApplicationRt.RecStatus, _autoMapper.Mapper.Map<SetShareApplicationDtlRt[], ShareApplicationDtlDomainRt[]>(pShareApplicationRt.Dtl), pShareApplicationRt.AppliedReason, pShareApplicationRt.ExaminedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult ExamineShareApplication(SetShareApplicationExaminedRt pShareApplicationExaminedRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _shareApplicationService.ExamineShareApplication(pShareApplicationExaminedRt.RowID, pShareApplicationExaminedRt.ExaminedBy, (char)pShareApplicationExaminedRt.RecStatus, _autoMapper.Mapper.Map<SetShareApplicationDtlRt[], ShareApplicationDtlDomainRt[]>(pShareApplicationExaminedRt.Dtl), pShareApplicationExaminedRt.AppliedReason, pShareApplicationExaminedRt.ExaminedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult CancelShareApplication(SetAgentApplicationCancelledRt pShareApplicationCancelledRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _shareApplicationService.CancelShareApplication(pShareApplicationCancelledRt.RowID, pShareApplicationCancelledRt.UpdBy);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult ResubmitShareApplication(SetShareApplicationResubmittedRt pShareApplicationResubmittedRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _shareApplicationService.ResubmitShareApplication(pShareApplicationResubmittedRt.RowID, pShareApplicationResubmittedRt.ResubmittedBy, _autoMapper.Mapper.Map<SetShareApplicationDtlRt[], ShareApplicationDtlDomainRt[]>(pShareApplicationResubmittedRt.Dtl), pShareApplicationResubmittedRt.AppliedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        #endregion
        #region 1.2 Get
        [HttpPost]
        public IHttpActionResult GetShareApplication(GetAgentApplicationRt pShareApplicationRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetShareApplicationRp rp = new GetShareApplicationRp();
            Func<SUNCRMApiResponseBase, GetShareApplicationRp> logic = pRp => {
                GetShareApplicationRp response = (GetShareApplicationRp)pRp;
                response.Result = _shareApplicationService.RetrieveShareApplicationBy(pShareApplicationRt.RowID, pShareApplicationRt.UserID);
                return response;
            };
            return Json(Execute(rp, logic));
        }

        [HttpPost]
        public IHttpActionResult GetShareApplicationPreloadData(GetShareApplicationPreloadDataRt pShareApplicationRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetShareApplicationPreloadDataRp rp = new GetShareApplicationPreloadDataRp();
            Func<SUNCRMApiResponseBase, GetShareApplicationPreloadDataRp> logic = pRp => {
                GetShareApplicationPreloadDataRp response = (GetShareApplicationPreloadDataRp)pRp;
                response.Result = _shareApplicationService.RetrieveShareApplicationPreloadDataBy(pShareApplicationRt.UserRID, pShareApplicationRt.AgentCodeIn, pShareApplicationRt.CurrCode);
                return response;
            };
            return Json(Execute(rp, logic));
        }

        [HttpPost]
        public IHttpActionResult GetAgentLatestShareApplication(GetAgentLatestAgentApplicationRt pShareApplicationRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetAgentLatestShareApplicationRp rp = new GetAgentLatestShareApplicationRp();
            Func<SUNCRMApiResponseBase, GetAgentLatestShareApplicationRp> logic = pRp => {
                GetAgentLatestShareApplicationRp response = (GetAgentLatestShareApplicationRp)pRp;
                response.Result = _shareApplicationService.RetrieveAgentLatestShareApplicationBy(pShareApplicationRt.AgentCodeIn);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        #endregion
    }
}
