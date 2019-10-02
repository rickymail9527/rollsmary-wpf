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

        #region "18.1"
        /// <summary>
        ///18.1 Get Agent Chip Tran  存款結賒
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("getAgentChipTranList")]
        [HttpPost]
        public JsonResult<GetAgentChipTranListRp> GetAgentChipTranList([FromBody] GetAgentChipTranListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentChipTranList(pRt);
            return Json(_rp);
        }

        /// <summary>
        ///18.1.1 Get Agent Chip Tran Dtl 存款結賒Details
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("getAgentChipTranDtl")]
        [HttpPost]
        public JsonResult<GetAgentChipTranDtlRp> GetAgentChipTranDtl([FromBody] GetAgentProfileChipTranDtlRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentChipTranDtl(pRt);
            return Json(_rp);
        }

        #endregion "end 18.1"

        #region "18.2"
        /// <summary>
        /// 18.2.1 Get Agent Profile OverdueMarkerSet 下線過期出碼通知
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("getAgentProfileOverdueMarkerSet")]
        [HttpPost]
        public JsonResult<GetAgentProfileOverdueMarkerSetRp> GetAgentProfileOverdueMarkerSet([FromBody] GetAgentProfileOverdueMarkerSetRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentProfileOverdueMarkerSet(pRt);

            return Json(_rp);
        }

        #endregion "18.2"

        #region "18.3"
        /// <summary>
        ///18.3.1 Get Agent Profile Condition Set  下線戶口條件設定
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("getAgentProfileConditionSet")]
        [HttpPost]
        public JsonResult<GetAgentProfileConditionSetRp> GetAgentProfileConditionSet([FromBody] GetAgentProfileConditionSetRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentProfileConditionSet(pRt);
            return Json(_rp);
        }

        #endregion "end 18.3"

        #region  "18.4"

        /// <summary>
        /// 18.4.1 Get Agent Profile CommSet List   佣金設定
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("getAgentProfileCommSetList")]
        [HttpPost]
        public JsonResult<GetAgentProfileCommSetListRp> GetAgentProfileCommSetList([FromBody] GetAgentProfileCommSetListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentProfileCommSetList(pRt);

            return Json(_rp);
        }



        /// <summary>
        /// 18.4.2 Get Agent Profile CommSet Location List    佣金設定-地区
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("getAgentProfileCommSetLocationList")]
        [HttpPost]
        public JsonResult<GetAgentProfileCommSetLocationListRp> GetAgentProfileCommSetLocationList([FromBody] GetAgentProfileCommSetLocationListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentProfileCommSetLocationList(pRt);

            return Json(_rp);
        }




        /// <summary>
        /// 18.4.3 Get Agent Profile CommSet Comp List   佣金設定-公司(按地區列表該地區所有公司)
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("getAgentProfileCommSetCompList")]
        [HttpPost]
        public JsonResult<GetAgentProfileCommSetCompListRp> GetAgentProfileCommSetCompList([FromBody] GetAgentProfileCommSetCompListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentProfileCommSetCompList(pRt);

            return Json(_rp);
        }




        /// <summary>
        /// 18.4.4  Get Agent Profile CommSet CurrCode List   佣金設定-按貨幣
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("getAgentProfileCommSetCurrCodeList")]
        [HttpPost]
        public JsonResult<GetAgentProfileCommSetCurrCodeListRp> GetAgentProfileCommSetCurrCodeList([FromBody] GetAgentProfileCommSetCurrCodeListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentProfileCommSetCurrCodeList(pRt);

            return Json(_rp);
        }


        #endregion "18.4"

        #region  "18.5"

        /// <summary>
        /// 18.5.1 Get Agent Profile BPlayRatio List  B仔佔成
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("getAgentProfileBPlayRatioList")]
        [HttpPost]
        public JsonResult<GetAgentProfileBPlayRatioListRp> GetAgentProfileBPlayRatioList([FromBody] GetAgentProfileBPlayRatioListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentProfileBPlayRatioList(pRt);

            return Json(_rp);
        }



        /// <summary>
        /// 18.5.2 Get Agent Profile BPlayRatio  Comp List  B仔佔成-地區（澳門） 
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("getAgentProfileBPlayRatioCompList")]
        [HttpPost]
        public JsonResult<GetAgentProfileBPlayRatioCompListRp> GetAgentProfileBPlayRatioCompList([FromBody] GetAgentProfileBPlayRatioCompListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentProfileBPlayRatioCompList(pRt);

            return Json(_rp);
        }


        #endregion "END 18.5"

        #region "18.6"
        /// <summary>
        /// 18.6.1 Get Agent Profile ConditionSet List  下線獨立戶口設置 
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("getAgentProfileConditionSetList")]
        [HttpPost]
        public JsonResult<GetAgentProfileConditionSetListRp> GetAgentProfileConditionSetList([FromBody] GetAgentProfileConditionSetListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentProfileConditionSetList(pRt);

            return Json(_rp);
        }


        /// <summary>
        /// 18.6.2 Get Agent Profile SelfConditionSet    下線獨立戶口設置 （本戶口設定）
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("getAgentProfileSelfConditionSet")]
        [HttpPost]
        public JsonResult<GetAgentProfileSelfConditionSetRp> GetAgentProfileSelfConditionSet([FromBody] GetAgentProfileSelfConditionSetRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentProfileSelfConditionSet(pRt);

            return Json(_rp);
        }


        /// <summary>
        /// 18.6.3 Get Agent Profile DownConditionSet    下線獨立戶口設置 （下線戶口設定）
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("getAgentProfileDownConditionSet")]
        [HttpPost]
        public JsonResult<GetAgentProfileDownConditionSetRp> GetAgentProfileDownConditionSet([FromBody] GetAgentProfileDownConditionSetRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentProfileDownConditionSet(pRt);

            return Json(_rp);
        }


        /// <summary>
        /// 18.6.4 Get Agent Profile CreditSet  List   下線獨立戶口設置 （批額設定）
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("getAgentProfileCreditSetList")]
        [HttpPost]
        public JsonResult<GetAgentProfileCreditSetListRp> GetAgentProfileCreditSetList([FromBody] GetAgentProfileCreditSetListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentProfileCreditSetList(pRt);

            return Json(_rp);
        }

        /// <summary>
        /// 18.6.5 Check For SetAgentProfileCreditSet   (Check 批額設定）
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        /// 
        [ActionName("checkForSetAgentProfileCreditSet")]
        [HttpPost]
        public JsonResult<CheckForSetAgentProfileCreditSetRp> CheckForSetAgentProfileCreditSet([FromBody] CheckForSetAgentProfileCreditSetRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.CheckForSetAgentProfileCreditSet(pRt);
            return Json(_rp);
        }

        #endregion "END 18.6"

        #region "18.7"
        /// <summary>
        ///18.7.1 Get Agent Profile Hold Chip Tran 凍結下線存款
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>

        [ActionName("getAgentProfileHoldChipTranList")]
        [HttpPost]
        public JsonResult<GetAgentProfileHoldChipTranListRp> GetAgentProfileHoldChipTranList([FromBody] GetAgentProfileHoldChipTranListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentProfileHoldChipTranList(pRt);
            return Json(_rp);
        }


        #endregion "end 18.7"

        #region "18.8"
        /// <summary>
        ///18.8  取得APP Setting(股東是否可在APP進行修改)
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("getAgentProfileSetting")]
        [HttpPost]
        public JsonResult<GetAgentProfileSettingRp> GetAgentProfileSetting(GetAgentProfileSettingRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            GetAgentProfileSettingRp _rp = _dao.GetAgentProfileSetting(pRt);
            return Json(_rp);

        }

        #endregion "18.8"

        #region "18.9"
        /// <summary>
        ///18.9 Get CurrList ByCompNo 取得地區公司
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("getCurrListByCompNo")]
        [HttpPost]
        public JsonResult<GetCurrListByCompNoRp> GetCurrListByCompNo(GetCurrListByCompNoRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            GetCurrListByCompNoRp _rp = _dao.GetCurrListByCompNo(pRt);
            return Json(_rp);

        }

        #endregion "18.9"

        #region "18.10"
        /// <summary>
        ///18.10 Get All CurrList  取得所有地區公司貨幣
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("getAllCurrList")]
        [HttpPost]
        public JsonResult<GetAllCurrListRp> GetAllCurrList(GetAllCurrListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            GetAllCurrListRp _rp = _dao.GetAllCurrList(pRt);
            return Json(_rp);

        }

        #endregion "18.10"

        #region "18.11"
        /// <summary>
        ///18.11 Get AgentList By UpLvlAgentCodeIn 取得下線戶口List
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [ActionName("getAgentListByUpLvlAgentCodeIn")]
        [HttpPost]
        public JsonResult<GetAgentListByUpLvlAgentCodeInRp> GetAgentListByUpLvlAgentCodeIn(GetAgentListByUpLvlAgentCodeInRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            GetAgentListByUpLvlAgentCodeInRp _rp = _dao.GetAgentListByUpLvlAgentCodeIn(pRt);
            return Json(_rp);

        }

        #endregion "18.11"

        #region "18.12"
        [ActionName("checkForSetAgentProfileDownConditionSet")]
        [HttpPost]
        public JsonResult<CheckForSetAgentProfileDownConditionSetRp> CheckForSetAgentProfileDownConditionSet([FromBody] CheckForSetAgentProfileDownConditionSetRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.CheckForSetAgentProfileDownConditionSet(pRt);
            return Json(_rp);
        }
        #endregion

    }
}