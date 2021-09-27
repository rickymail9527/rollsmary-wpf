using RollsMary.WebAPI.Finance.Info;
using RollsMary.WebAPI.Finance.Models.Filter;
using RollsMary.WebAPI.Finance.Models.V2;
using RollsMary.WebAPI.Finance.SystemClass;
using System.Web.Http;

namespace RollsMary.WebAPI.Finance.Controllers.V5 {
    [AcceptNonCrypt]
    public class SunSupremeInternalController : ApiController {
        [ActionName("get_version")]
        [HttpGet, HttpPost]
        public string GetVersion() {
            return "V5 Internal";
        }

        #region 1.6 [BO] 核對槍手行動碼
        //1.6 [BO] Get User Info By Action Code 核對槍手行動碼
        [ActionName("getUserInfoByActionCode")]
        [HttpPost]
        public IHttpActionResult GetUserInfoByActionCode([FromBody] GetUserInfoByActionCodeRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetUserInfoByActionCode(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.8 [BO] 一次性密碼認證請求
        //1.8 [BO] Set RequestId 一次性密碼認證請求
        [ActionName("setRequestId")]
        [HttpPost]
        [SystemMaintenanceFilter]
        public IHttpActionResult SetRequestId([FromBody] SetRequestIdRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.SetRequestId(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.10 [BO] 重設一次性密碼
        //1.10 [BO] Reset One Time Password 重設一次性密碼
        [ActionName("resetOneTimePassword")]
        [HttpPost]
        [SystemMaintenanceFilter]
        public IHttpActionResult ResetOneTimePassword([FromBody] ResetOneTimePasswordRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.ResetOneTimePassword(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.18 [BO] 獲取戶口帳戶資料 (按搜索戶口)
        //1.18 [BO] Get Agent Info By AgentCodeIn 獲取戶口帳戶資料 (按搜索戶口)
        [ActionName("getAgentInfoByAgentCodeIn")]
        [HttpPost]
        [SystemMaintenanceFilter]
        public IHttpActionResult GetAgentInfoByAgentCodeIn([FromBody] GetAgentInfoByAgentCodeInRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentInfoByAgentCodeIn(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.28 [BO] 核對戶口JWT Token
        //1.28 [BO] Validate JWT Tokwn 核對戶口JWT Token
        [ActionName("validateJwtToken")]
        [HttpPost]
        [SystemMaintenanceFilter]
        public IHttpActionResult ValidateJwtToken([FromBody] ValidateeJwtTokenRt pRt) {
            ValidateeJwtTokenRp _rp = new ValidateeJwtTokenRp();
            return Ok(_rp);
        }
        #endregion

        #region 15.1 [BO] 獲取戶口的電話列表
        //15.1 [BO] Get Agent Tel List 獲取戶口的電話列表
        [ActionName("getAgentTelList")]
        [HttpPost]
        public IHttpActionResult GetAgentTelList([FromBody] GetAgentTelListRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentTelList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.2 [BO] 新增或修改戶口電話綁定手機
        //15.2 [BO] Set Agent Tel 新增或修改戶口電話綁定手機
        [ActionName("setAgentTel")]
        [HttpPost]
        public IHttpActionResult SetAgentTel([FromBody] SetAgentTelRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.SetAgentTel(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.3 [BO] 獲取戶口搜索結果
        //15.3 [BO] Get Agent Search 獲取戶口搜索結果
        [ActionName("getAgentSearch")]
        [HttpPost]
        public IHttpActionResult GetAgentSearch([FromBody] GetAgentSearchRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentSearch(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.4 [BO] 獲取電話區號列表
        //15.4 [BO] Get DialCode List 獲取電話區號列表
        [ActionName("getDialCodeList")]
        [HttpPost]
        public IHttpActionResult GetDialCodeList([FromBody] GetDialCodeListRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetDialCodeList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.5 [BO] 停用/啟用戶口電話號碼
        //15.5 [BO] Set Agent Tel SysStatus 停用/啟用戶口電話號碼
        [ActionName("setAgentTelSysStatus")]
        [HttpPost]
        public IHttpActionResult SetAgentTelSysStatus([FromBody] SetAgentTelSysStatusRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.SetAgentTelSysStatus(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.6 [BO] 登出戶口電話號碼
        //15.6 [BO] Logout Agent Tel 登出戶口電話號碼
        [ActionName("logoutAgentTel")]
        [HttpPost]
        public IHttpActionResult LogoutAgentTel([FromBody] LogoutAgentTelRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.LogoutAgentTel(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.7 [BO] 獲取電話登入設備列表
        //15.7 [BO] Get Tel Login Device List 獲取戶口的電話登入設備列表
        [ActionName("getTelLoginDeviceList")]
        [HttpPost]
        public IHttpActionResult GetTelLoginDeviceList([FromBody] GetTelLoginDeviceListRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetTelLoginDeviceList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.8 [BO] 獲取戶口的電話詳情
        //15.8 [BO] Get Agent Tel Detail 獲取戶口的電話詳情
        [ActionName("getAgentTelDetail")]
        [HttpPost]
        public IHttpActionResult GetAgentTelDetail([FromBody] GetAgentTelDetailRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentTelDetail(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.9 [BO] 設置戶口登錄需要兩步驗證 
        //15.9 [BO] Set Login Need Special OTP 設置戶口登錄需要兩步驗證
        [ActionName("setLoginNeedSpecialOTP")]
        [HttpPost]
        public IHttpActionResult BoSetLoginNeedSpecialOTP([FromBody] SetLoginNeedSpecialOTPRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.BoSetLoginNeedSpecialOTP(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.10 [BO] 獲取戶口查數易賬戶記錄 
        //15.10 [BO] Get Account Info Setting  獲取戶口查數易賬戶記錄
        [ActionName("getAccountInfoSetting")]
        [HttpPost]
        public IHttpActionResult GetAccountInfoSetting([FromBody] GetAccountInfoSettingRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAccountInfoSetting(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.11 [BO] 設置戶口查數易賬戶記錄 
        //15.11 [BO] Set Account Info Setting 設置戶口查數易賬戶記錄
        [ActionName("setAccountInfoSetting")]
        [HttpPost]
        public IHttpActionResult SetAccountInfoSetting([FromBody] SetAccountInfoSettingRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.SetAccountInfoSetting(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.12 [BO]  獲取戶口電話鎖定狀態
        //15.12 [BO] Get Agent Tel Lock Status 獲取戶口電話鎖定狀態
        [ActionName("getAgentTelLockStatus")]
        [HttpPost]
        public IHttpActionResult GetAgentTelLockStatus([FromBody] GetAgentTelLockStatusRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentTelLockStatus(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.13 [BO] 帳房員工資料
        //15.13 [BO] Get Cage Details 帳房員工資料
        [ActionName("getCageDetails")]
        [HttpPost]
        public IHttpActionResult GetCageDetails([FromBody] GetCageDetailsRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetCageDetails(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.14 [BO] 帳房登入
        //15.14 [BO] Cage Login 帳房登入
        [ActionName("cageLogin")]
        [HttpPost]
        public IHttpActionResult CageLogin([FromBody] CageLoginRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.CageLogin(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.15 [BO] 電話操作 - 解鎖
        //15.15 [BO] Unlock Agent Tel 電話操作 - 解鎖
        [ActionName("unlockAgentTel")]
        [HttpPost]
        public IHttpActionResult UnlockAgentTel([FromBody] UnlockAgentTelRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.UnlockAgentTel(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.16 [BO] 電話操作 - 臨時驗證碼
        //15.16 [BO] Temp One Time Password 電話操作 - 臨時驗證碼
        [ActionName("tempOneTimePassword")]
        [HttpPost]
        public IHttpActionResult TempOneTimePassword([FromBody] TempOneTimePasswordRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.TempOneTimePassword(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.17 [BO] 獲取戶口的電話列表 - 授權身份列表
        //15.17 [BO] Get Agent Type List 獲取戶口的電話列表 - 授權身份列表
        [ActionName("getAgentTypeList")]
        [HttpPost]
        public IHttpActionResult GetAgentTypeList([FromBody] GetAgentTypeListRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentTypeList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.18 [BO] 帳房登入密碼加密版
        //15.18 [BO] Cage Login with encrypted password 帳房登入密碼加密版
        [ActionName("cageLoginEncrypted")]
        [HttpPost]
        public IHttpActionResult CageLoginEncrypted([FromBody] CageLoginRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.CageLoginEncrypted(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 21.2 [BO] 系統維護-維護設定
        //21.2 [BO] Set System Maintenance 系統維護-維護設定
        [ActionName("setSysMaintenance")]
        [HttpPost]
        public IHttpActionResult SetSystemMaintenance([FromBody] SetSystemMaintenanceRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.SetSystemMaintenance(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 23.1 [BO] 確定條款
        //23.1 [BO] 確定條款
        [ActionName("confirmAppTerms")]
        [HttpPost]
        public IHttpActionResult ConfirmAppTerms([FromBody] ConfirmAppTermsRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.ConfirmAppTerms(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 23.2 最新條款
        //23.2 最新條款
        [ActionName("getLastFinAppTerms")]
        [HttpPost]
        public IHttpActionResult GetLastFinAppTerms([FromBody] GetLastFinAppTermsRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetLastFinAppTerms(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 23.3 [BO] 新增/修改條款
        //23.2 最新條款
        [ActionName("setFinAppTerms")]
        [HttpPost]
        public IHttpActionResult SetFinAppTerms([FromBody] SetFinAppTermsRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.SetFinAppTerms(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 24.2 獲取未讀訊息Badge總數
        //24.2 獲取未讀訊息Badge總數
        [ActionName("getSMSBadgeCountByTel")]
        [HttpPost]
        public IHttpActionResult GetSMSBadgeCountByTel([FromBody] GetSMSTotUnreadByTelRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetSMSTotUnreadByTel(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 24.3 get look up
        //24.3 get look up
        [ActionName("getSupremeLookUp")]
        [HttpPost]
        public IHttpActionResult GetSupremeLookUp() {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetSupremeLookUp();
            return Ok(_rp);
        }
        #endregion
    }
}