using RollsMary.WebAPI.SUN.DomainService.NonStandardLossNotice;
using RollsMary.WebAPI.SUN.Models.ApiNonStandardLossNotice;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System;
using System.Web.Http;

namespace RollsMary.WebAPI.SUN.Controllers.V1 {
    public class ApiNonStandardLossNoticeController : ApiSUNControllerBase {
        private INonStandardLossNoticeService _nonStandardLossNoticeService;
        public ApiNonStandardLossNoticeController(INonStandardLossNoticeService pNonStandardLossNoticeService) {
            _nonStandardLossNoticeService = pNonStandardLossNoticeService;
        }
        #region 1.0 Set
        [HttpPost]
        public IHttpActionResult SetNonStandardLossNotice(SetNonStandardLossNoticeRt pNonStandardLossNoticeRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            var rp = new SetNonStandardLossNoticeRp();
            Func<SUNCRMApiResponseBase, SetNonStandardLossNoticeRp> logic = pRp => {
                SetNonStandardLossNoticeRp response = (SetNonStandardLossNoticeRp)pRp;
                response = _nonStandardLossNoticeService.SetNonStandardLossNotice(pNonStandardLossNoticeRt.NonStandardLossNoticeList, pNonStandardLossNoticeRt.ExecutedBy);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        #endregion
        #region 1.1 Get
        [HttpPost]
        public IHttpActionResult GetTotalNonStandardLossNotices(GetNonStandardLossNoticeTotalByStatusRt pNonStandardLossNoticeTotalByStatusRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetNonStandardLossNoticeTotalByStatusRp rp = new GetNonStandardLossNoticeTotalByStatusRp();
            Func<SUNCRMApiResponseBase, GetNonStandardLossNoticeTotalByStatusRp> logic = pRp => {
                GetNonStandardLossNoticeTotalByStatusRp response = (GetNonStandardLossNoticeTotalByStatusRp)pRp;
                response.Result = _nonStandardLossNoticeService.RetrieveNonStandardLossNoticeTotalByStatus(pNonStandardLossNoticeTotalByStatusRt.UsrRID, pNonStandardLossNoticeTotalByStatusRt.RecTypeKeys, pNonStandardLossNoticeTotalByStatusRt.RecStatusKeys, pNonStandardLossNoticeTotalByStatusRt.Keywords);
                return response;
            };
            return Json(Execute(rp, logic));
        }

        [HttpPost]
        public IHttpActionResult GetNonStandardLossNoticeList(GetNonStandardLossNoticeListByStatusRt pNonStandardLossNoticeListByStatusRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetNonStandardLossNoticeListByStatusRp rp = new GetNonStandardLossNoticeListByStatusRp();
            Func<SUNCRMApiResponseBase, GetNonStandardLossNoticeListByStatusRp> logic = pRp => {
                GetNonStandardLossNoticeListByStatusRp response = (GetNonStandardLossNoticeListByStatusRp)pRp;
                var result = _nonStandardLossNoticeService.RetrieveNonStandardLossNoticeListByStatus(pNonStandardLossNoticeListByStatusRt.UsrRID, pNonStandardLossNoticeListByStatusRt.RecTypeKeys, pNonStandardLossNoticeListByStatusRt.RecStatusKeys, pNonStandardLossNoticeListByStatusRt.Keywords, pNonStandardLossNoticeListByStatusRt.Page, pNonStandardLossNoticeListByStatusRt.PageSize);
                response.RecordCount = result.Item1;
                response.Result = result.Item2;
                return response;
            };
            return Json(Execute(rp, logic));
        }

        [HttpPost]
        public IHttpActionResult GetNonStandardLossNotice(GetNonStandardLossNoticeRt pNonStandardLossNoticeRt) {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetNonStandardLossNoticeRp rp = new GetNonStandardLossNoticeRp();
            Func<SUNCRMApiResponseBase, GetNonStandardLossNoticeRp> logic = pRp => {
                GetNonStandardLossNoticeRp response = (GetNonStandardLossNoticeRp)pRp;
                response.Result = _nonStandardLossNoticeService.RetrieveNonStandardLossNoticeBy(pNonStandardLossNoticeRt.RowID, pNonStandardLossNoticeRt.UsrRID);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        #endregion
    }
}
