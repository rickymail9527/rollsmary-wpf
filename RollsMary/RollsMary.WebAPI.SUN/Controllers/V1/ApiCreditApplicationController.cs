using RollsMary.WebAPI.SUN.DomainService.CreditApplication;
using RollsMary.WebAPI.SUN.Models.ApiCreditApplication;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System;
using System.Web.Http;

namespace RollsMary.WebAPI.SUN.Controllers.V1 {
    public class ApiCreditApplicationController : ApiSUNControllerBase {
        private ICreditApplicationService _creditApplicationService;
        public ApiCreditApplicationController(ICreditApplicationService pCreditApplicationService) {
            _creditApplicationService = pCreditApplicationService;
        }
        #region 1.0 Creation
        [HttpPost]
        public IHttpActionResult CreateCreditApplication(SetCreditApplicationCreatedRt pCreditApplicationCreatedRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetCreditApplicationRp();
            Func<SUNCRMApiResponseBase, SetCreditApplicationRp> logic = pRp => {
                SetCreditApplicationRp response = (SetCreditApplicationRp)pRp;
                response = _creditApplicationService.CreateCreditApplication(pCreditApplicationCreatedRt.CreatedBy, pCreditApplicationCreatedRt.AgentCodeIn, pCreditApplicationCreatedRt.CreditType, pCreditApplicationCreatedRt.EffectiveDate, pCreditApplicationCreatedRt.CreditExpiryDate, pCreditApplicationCreatedRt.AppliedAmt, pCreditApplicationCreatedRt.CurrCode, pCreditApplicationCreatedRt.AppliedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        #endregion
        #region 1.1 Update
        [HttpPost]
        public IHttpActionResult SetCreditApplication(SetCreditApplicationRt pCreditApplicationRt)
        {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetCreditApplicationRp();
            Func<SUNCRMApiResponseBase, SetCreditApplicationRp> logic = pRp => {
                SetCreditApplicationRp response = (SetCreditApplicationRp)pRp;
                response = _creditApplicationService.SetCreditApplication(pCreditApplicationRt.RowID, pCreditApplicationRt.UpdBy, (char)pCreditApplicationRt.RecStatus, pCreditApplicationRt.CreditType, pCreditApplicationRt.EffectiveDate, pCreditApplicationRt.CreditExpiryDate, pCreditApplicationRt.AppliedAmt, pCreditApplicationRt.CurrCode, pCreditApplicationRt.AppliedReason, pCreditApplicationRt.ExaminedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult ExamineCreditApplication(SetCreditApplicationExaminedRt pCreditApplicationExaminedRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetCreditApplicationRp();
            Func<SUNCRMApiResponseBase, SetCreditApplicationRp> logic = pRp => {
                SetCreditApplicationRp response = (SetCreditApplicationRp)pRp;
                response = _creditApplicationService.ExamineCreditApplication(pCreditApplicationExaminedRt.RowID, pCreditApplicationExaminedRt.ExaminedBy, (char)pCreditApplicationExaminedRt.RecStatus, pCreditApplicationExaminedRt.AppliedAmt, pCreditApplicationExaminedRt.ExaminedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult CancelCreditApplication(SetCreditApplicationCancelledRt pCreditApplicationCancelledRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetCreditApplicationRp();
            Func<SUNCRMApiResponseBase, SetCreditApplicationRp> logic = pRp => {
                SetCreditApplicationRp response = (SetCreditApplicationRp)pRp;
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
            var rp = new SetCreditApplicationRp();
            Func<SUNCRMApiResponseBase, SetCreditApplicationRp> logic = pRp => {
                SetCreditApplicationRp response = (SetCreditApplicationRp)pRp;
                response = _creditApplicationService.ResubmitCreditApplication(pCreditApplicationResubmittedRt.RowID, pCreditApplicationResubmittedRt.ResubmittedBy, pCreditApplicationResubmittedRt.AppliedAmt, pCreditApplicationResubmittedRt.AppliedReason);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        #endregion
        #region 1.2 Get
        [HttpPost]
        public IHttpActionResult GetTotalCreditApplications(GetCreditApplicationTotalByStatusRt pCreditApplicationTotalByStatusRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetCreditApplicationTotalByStatusRp rp = new GetCreditApplicationTotalByStatusRp();
            Func<SUNCRMApiResponseBase, GetCreditApplicationTotalByStatusRp> logic = pRp => {
                GetCreditApplicationTotalByStatusRp response = (GetCreditApplicationTotalByStatusRp)pRp;
                response.Result = _creditApplicationService.RetrieveCreditApplicationTotalByStatus(pCreditApplicationTotalByStatusRt.UserID, pCreditApplicationTotalByStatusRt.CreditType, null, pCreditApplicationTotalByStatusRt.Keywords);
                return response;
            };
            return Json(Execute(rp, logic));
        }

        [HttpPost]
        public IHttpActionResult GetCreditApplicationList(GetCreditApplicationListByStatusRt pCreditApplicationListByStatusRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetCreditApplicationListByStatusRp rp = new GetCreditApplicationListByStatusRp();
            Func<SUNCRMApiResponseBase, GetCreditApplicationListByStatusRp> logic = pRp => {
                GetCreditApplicationListByStatusRp response = (GetCreditApplicationListByStatusRp)pRp;
                var result = _creditApplicationService.RetrieveCreditApplicationListByStatus(pCreditApplicationListByStatusRt.UserID, pCreditApplicationListByStatusRt.CreditType, pCreditApplicationListByStatusRt.RecStatusKeys, pCreditApplicationListByStatusRt.Keywords, pCreditApplicationListByStatusRt.Page, pCreditApplicationListByStatusRt.PageSize);
                response.RecordCount = result.Item1;
                response.Result = result.Item2;
                return response;
            };
            return Json(Execute(rp, logic));
        }

        [HttpPost]
        public IHttpActionResult GetCreditApplication(GetCreditApplicationRt pCreditApplicationRt) {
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
        #endregion
    }
}
