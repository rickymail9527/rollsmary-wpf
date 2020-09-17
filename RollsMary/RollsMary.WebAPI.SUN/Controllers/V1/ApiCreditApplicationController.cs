using RollsMary.WebAPI.SUN.DomainService.CreditApplication;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Models.ApiCreditApplication;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using System;
using System.Web.Http;

namespace RollsMary.WebAPI.SUN.Controllers.V1 {
    public class ApiCreditApplicationController : ApiSUNControllerBase {
        private ICreditApplicationService _creditApplicationService;
        private readonly IAutoMapper _autoMapper;
        public ApiCreditApplicationController(ICreditApplicationService pCreditApplicationService, IAutoMapper pAutoMapper) {
            _creditApplicationService = pCreditApplicationService;
            _autoMapper = pAutoMapper;
        }
        #region 1.0 Creation
        [HttpPost]
        public IHttpActionResult CreateCreditApplication(SetCreditApplicationCreatedRt pCreditApplicationCreatedRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _creditApplicationService.CreateCreditApplication(pCreditApplicationCreatedRt.CreatedBy, pCreditApplicationCreatedRt.AgentCodeIn, pCreditApplicationCreatedRt.SubRecType, pCreditApplicationCreatedRt.CreditExpiryDate, pCreditApplicationCreatedRt.AppliedAmt, pCreditApplicationCreatedRt.CurrCode, _autoMapper.Mapper.Map<SetCreditApplicationCreatedDtlRt[], CreditApplicationDtlDomainRt[]>(pCreditApplicationCreatedRt.Dtl), pCreditApplicationCreatedRt.AppliedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        #endregion
        #region 1.1 Update
        [HttpPost]
        public IHttpActionResult SetCreditApplication(SetCreditApplicationRt pCreditApplicationRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _creditApplicationService.SetCreditApplication(pCreditApplicationRt.RowID, pCreditApplicationRt.UpdBy, (char)pCreditApplicationRt.RecStatus, pCreditApplicationRt.CreditExpiryDate, pCreditApplicationRt.AppliedAmt, pCreditApplicationRt.CurrCode, _autoMapper.Mapper.Map<SetCreditApplicationDtlRt[], CreditApplicationDtlDomainRt[]>(pCreditApplicationRt.Dtl), pCreditApplicationRt.AppliedReason, pCreditApplicationRt.ExaminedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult ExamineCreditApplication(SetCreditApplicationExaminedRt pCreditApplicationExaminedRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _creditApplicationService.ExamineCreditApplication(pCreditApplicationExaminedRt.RowID, pCreditApplicationExaminedRt.ExaminedBy, (char)pCreditApplicationExaminedRt.RecStatus, pCreditApplicationExaminedRt.CreditExpiryDate, pCreditApplicationExaminedRt.AppliedAmt, pCreditApplicationExaminedRt.CurrCode, _autoMapper.Mapper.Map<SetCreditApplicationDtlRt[], CreditApplicationDtlDomainRt[]>(pCreditApplicationExaminedRt.Dtl), pCreditApplicationExaminedRt.AppliedReason, pCreditApplicationExaminedRt.ExaminedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult CancelCreditApplication(SetAgentApplicationCancelledRt pCreditApplicationCancelledRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _creditApplicationService.CancelCreditApplication(pCreditApplicationCancelledRt.RowID, pCreditApplicationCancelledRt.UpdBy);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult ResubmitCreditApplication(SetCreditApplicationResubmittedRt pCreditApplicationResubmittedRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetAgentApplicationRp();
            Func<SUNCRMApiResponseBase, SetAgentApplicationRp> logic = pRp => {
                SetAgentApplicationRp response = (SetAgentApplicationRp)pRp;
                response = _creditApplicationService.ResubmitCreditApplication(pCreditApplicationResubmittedRt.RowID, pCreditApplicationResubmittedRt.ResubmittedBy, pCreditApplicationResubmittedRt.CreditExpiryDate, pCreditApplicationResubmittedRt.AppliedAmt, pCreditApplicationResubmittedRt.CurrCode, _autoMapper.Mapper.Map<SetCreditApplicationDtlRt[], CreditApplicationDtlDomainRt[]>(pCreditApplicationResubmittedRt.Dtl), pCreditApplicationResubmittedRt.AppliedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        #endregion
        #region 1.2 Get
        [HttpPost]
        public IHttpActionResult GetCreditApplication(GetAgentApplicationRt pCreditApplicationRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetCreditApplicationRp rp = new GetCreditApplicationRp();
            Func<SUNCRMApiResponseBase, GetCreditApplicationRp> logic = pRp => {
                GetCreditApplicationRp response = (GetCreditApplicationRp)pRp;
                response.Result = _creditApplicationService.RetrieveCreditApplicationBy(pCreditApplicationRt.RowID, pCreditApplicationRt.UserID);
                return response;
            };
            return Json(Execute(rp, logic));
        }

        [HttpPost]
        public IHttpActionResult GetCreditApplicationPreloadData(GetCreditApplicationPreloadDataRt pCreditApplicationRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetCreditApplicationPreloadDataRp rp = new GetCreditApplicationPreloadDataRp();
            Func<SUNCRMApiResponseBase, GetCreditApplicationPreloadDataRp> logic = pRp => {
                GetCreditApplicationPreloadDataRp response = (GetCreditApplicationPreloadDataRp)pRp;
                response.Result = _creditApplicationService.RetrieveCreditApplicationPreloadDataBy(pCreditApplicationRt.AgentCodeIn, pCreditApplicationRt.SubRecType, pCreditApplicationRt.SubType, pCreditApplicationRt.CurrCode);
                return response;
            };
            return Json(Execute(rp, logic));
        }

        [HttpPost]
        public IHttpActionResult GetAgentLatestCreditApplication(GetAgentLatestCreditApplicationRt pCreditApplicationRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetAgentLatestCreditApplicationRp rp = new GetAgentLatestCreditApplicationRp();
            Func<SUNCRMApiResponseBase, GetAgentLatestCreditApplicationRp> logic = pRp => {
                GetAgentLatestCreditApplicationRp response = (GetAgentLatestCreditApplicationRp)pRp;
                response.Result = _creditApplicationService.RetrieveAgentLatestCreditApplicationBy(pCreditApplicationRt.AgentCodeIn, pCreditApplicationRt.SubRecType);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        #endregion
    }
}
