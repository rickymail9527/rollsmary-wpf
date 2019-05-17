using RollsMary.WebAPI.SUN.Info;
using RollsMary.WebAPI.SUN.Models.RequestModels.V2;
using RollsMary.WebAPI.SUN.Models.ResponseModels.V2;
using System.Configuration;
using System.Web.Http;
using System.Web.Http.Results;

namespace RollsMary.WebAPI.SUN.Controllers.V2 {
    /// <summary>
    /// Agent Profile 個人化設定
    /// 2018-12-07
    /// 要求:
    /// 1.參考SCM V2 的寫法
    /// 2.不要將GET DB 的CODE 寫在CONTROLLER ,加一個INFO 的一個CLASS 去ACCESS DB
    /// 3.API 名用回 CAMEL CASE 方法, 即是沒有"_" 但下一個字是大階的方法
    /// </summary>
    public class ApiSUNv2Controller : ApiController {
        public string __cs = ConfigurationManager.ConnectionStrings["SUNERPConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["SUNERPConnectionString"].ConnectionString;
        public string __csMary = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;


        [ActionName("getVersion")]
        [HttpGet, HttpPost]
        public string GetVersion() {
            return "V2";
        }

        /// <summary>
        /// 1
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("getAgentProfile")]
        [HttpPost]
        public JsonResult<GetAgentProfileRp> GetAgentProfile([FromBody] GetAgentProfileRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentProfile(pRt);

            return Json(_rp);
        }

        /// <summary>
        /// 2. Set Agent Profile 個人化設定(貸款到期前通知)
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("setAgentProfile")]
        [HttpPost]
        public JsonResult<SetAgentProfileRp> SetAgentProfile([FromBody] SetAgentProfileRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetAgentProfile(pRt);

            return Json(_rp);
        }


        /// <summary>
        /// 3. Get Agent Profile DefaultSet 下線預設條件
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("getAgentProfileDefaultSet")]
        [HttpPost]
        public JsonResult<GetAgentProfileDefaultSetRp> GetAgentProfileDefaultSet([FromBody] GetAgentProfileDefaultSetRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentProfileDefaultSet(pRt);

            return Json(_rp);
        }

        /// <summary>
        /// 4. Set Agent Profile DefaultSet 下線預設條件
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("setAgentProfileDefaultSet")]
        [HttpPost]
        public JsonResult<SetAgentProfileDefaultSetRp> SetAgentProfileDefaultSet([FromBody] SetAgentProfileDefaultSetRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetAgentProfileDefaultSet(pRt);

            return Json(_rp);
        }

        /// <summary>
        ///5. Get Agent Profile Set List 下線戶口設定列表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("getAgentProfileSetList")]
        [HttpPost]
        public JsonResult<GetAgentProfileSetListRp> GetAgentProfileSetList([FromBody] GetAgentProfileSetListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentProfileSetList(pRt);

            return Json(_rp);
        }


        /// <summary>
        /// 6. Get Agent Profile Set 下線戶口設定
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("getAgentProfileSet")]
        [HttpPost]
        public JsonResult<GetAgentProfileSetRp> GetAgentProfileSet([FromBody] GetAgentProfileSetRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentProfileSet(pRt);

            return Json(_rp);
        }


        /// <summary>
        /// 7. Set Agent Profile Set   下線戶口設定
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("setAgentProfileSet")]
        [HttpPost]
        public JsonResult<SetAgentProfileSetRp> SetAgentProfileSet([FromBody] SetAgentProfileSetRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetAgentProfileSet(pRt);

            return Json(_rp);
        }


        /// <summary>
        /// 8. Get Agent Profile Overdue Approval 下線過期貸款批示
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("getAgentProfileOverdueApproval")]
        [HttpPost]
        public JsonResult<GetAgentProfileOverdueApprovalRp> GetAgentProfileOverdueApproval([FromBody]GetAgentProfileOverdueApprovalRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentProfileOverdueApproval(pRt);

            return Json(_rp);
        }


        /// <summary>
        ///  9. Set Agent Profile Overdue Approval 下線過期借款批示
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("setAgentProfileOverdueApproval")]
        [HttpPost]
        public JsonResult<SetAgentProfileOverdueApprovalRp> SetAgentProfileOverdueApproval([FromBody] SetAgentProfileOverdueApprovalRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetAgentProfileOverdueApproval(pRt);

            return Json(_rp);
        }


        /// <summary>
        /// 10. Get Agent Profile Cust Credit List 獨立客人批額列表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("getAgentProfileCustCreditList")]
        [HttpPost]
        public JsonResult<GetAgentProfileCustCreditListRp> GetAgentProfileCustCreditList([FromBody] GetAgentProfileCustCreditListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentProfileCustCreditList(pRt);

            return Json(_rp);
        }


        /// <summary>
        /// 11. Get Agent Profile Cust Credit  獨立客人批額
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("getAgentProfileCustCredit")]
        [HttpPost]
        public JsonResult<GetAgentProfileCustCreditRp> GetAgentProfileCustCredit([FromBody] GetAgentProfileCustCreditRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentProfileCustCredit(pRt);

            return Json(_rp);
        }


        /// <summary>
        /// 12. Get Agent Profile Cust List  取得客人名單
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("getAgentProfileCustList")]
        [HttpPost]
        public JsonResult<GetAgentProfileCustListRp> GetAgentProfileCustList([FromBody] GetAgentProfileCustListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentProfileCustList(pRt);

            return Json(_rp);
        }


        /// <summary>
        /// 13. Set Agent Profile Cust Credit  獨立客人批額
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("setAgentProfileCustCredit")]
        [HttpPost]
        public JsonResult<SetAgentProfileCustCreditRp> SetAgentProfileCustCredit([FromBody] SetAgentProfileCustCreditRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetAgentProfileCustCredit(pRt);

            return Json(_rp);
        }


        /// <summary>
        /// 14. Get Agent Profile Call Period 接收電話時段
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("getAgentProfileCallPeriod")]
        [HttpPost]
        public JsonResult<GetAgentProfileCallPeriodRp> GetAgentProfileCallPeriod([FromBody] GetAgentProfileCallPeriodRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentProfileCallPeriod(pRt);

            return Json(_rp);
        }


        /// <summary>
        /// 15. Set Agent Profile Call Period 接收電話時段
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("setAgentProfileCallPeriod")]
        [HttpPost]
        public JsonResult<SetAgentProfileCallPeriodRp> SetAgentProfileCallPeriod([FromBody] SetAgentProfileCallPeriodRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetAgentProfileCallPeriod(pRt);

            return Json(_rp);
        }


        /// <summary>
        /// 16. Get Auth Agent Tel List  授權人電話號碼
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("getAgentProfileTelList")]
        [HttpPost]
        public JsonResult<GetAgentProfileTelListRp> GetAgentProfileTelList([FromBody] GetAgentProfileTelListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentProfileTelList(pRt);

            return Json(_rp);
        }


        /// <summary>
        ///17. Get Agent Profile Location List  地區列表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("getAgentProfileLocationList")]
        [HttpPost]
        public JsonResult<GetAgentProfileLocationListRp> GetAgentProfileLocationList([FromBody] GetAgentProfileLocationListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentProfileLocationList(pRt);

            return Json(_rp);
        }


    }
}