using RollsMary.WebAPI.Finance.Info;
using RollsMary.WebAPI.Finance.Models.Filter;
using RollsMary.WebAPI.Finance.Models.V2;
using System;
using System.Threading.Tasks;
using System.Web.Http;


namespace RollsMary.WebAPI.Finance.Controllers.V5 {
    public class SunSupremeController : ApiController {

        [ActionName("get_version")]
        [HttpGet, HttpPost]
        public string GetVersion() {
            return "V5";
        }

        #region 1.1 獲取登錄電話的狀態
        //1.1 Get Login Tel Status
        [ActionName("getLoginTelStatus")]
        [HttpPost]
        [DeviceHashActionFilter]
        [SystemMaintenanceFilter]
        public IHttpActionResult GetLoginTelStatus([FromBody] GetLoginTelStatusRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetLoginTelStatus(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.2 有密碼電話的登錄
        //1.2 Tel Login 有密碼電話的登錄
        [ActionName("telLogin")]
        [HttpPost]
        [SystemMaintenanceFilter]
        public IHttpActionResult TelLogin([FromBody] FinAppTelLoginRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.TelLogin(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.3 設置密碼
        //1.3 Set Agent Login Password 設置密碼
        [ActionName("setAgentLoginPassword")]
        [HttpPost]
        [SystemMaintenanceFilter]
        public IHttpActionResult SetAgentLoginPassword([FromBody] FinAppSetAgentLoginPasswordRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.SetAgentLoginPassword(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.4 電話忘記密碼
        #endregion

        #region 1.5 獲取登錄電話戶口列表
        //1.5 GetLoginTelAgentList 獲取登錄電話戶口列表
        [ActionName("getLoginTelAgentList")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetLoginTelAgentList([FromBody] FinAppGetLoginTelAgentListRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetLoginTelAgentList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.6 [BO] 核對槍手行動碼
        //Refer to FinanceInternalController
        #endregion

        #region 1.7 獲取驗證碼
        // Get Captcha 獲取驗證碼
        [ActionName("getCaptcha")]
        [HttpPost]
        [DeviceHashActionFilter]
        [SystemMaintenanceFilter]
        public IHttpActionResult GetCaptcha([FromBody] GetCaptchaRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetCaptcha(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.8 一次性密碼認證請求
        //1.8 Set RequestId 一次性密碼認證請求
        [ActionName("setRequestId")]
        [HttpPost]
        [SystemMaintenanceFilter]
        public IHttpActionResult SetRequestId([FromBody] SetRequestIdRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.SetRequestId(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.9 一次性密碼認證的確認
        //1.9 Set Verify All Pass 一次性密碼認證的確認
        [ActionName("setVerifyAllPass")]
        [HttpPost]
        [SystemMaintenanceFilter]
        public IHttpActionResult SetVerifyAllPass([FromBody] SetVerifyAllPassRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.SetVerifyAllPass(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.10 重設一次性密碼
        //1.10 Reset One Time Password 重設一次性密碼
        [ActionName("resetOneTimePassword")]
        [HttpPost]
        [SystemMaintenanceFilter]
        public IHttpActionResult ResetOneTimePassword([FromBody] ResetOneTimePasswordRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.ResetOneTimePassword(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.11 獲取戶口帳戶 (按搜索字符串)
        //1.11 Get Agent By Search Str 獲取戶口帳戶 (按搜索字符串)
        [ActionName("getAgentBySearchStr")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAgentBySearchStr([FromBody] GetAgentBySearchStrRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentBySearchStr(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.12 跳過一次性密碼認證的確認
        //1.12 Set Skip Verify All Pass 跳過一次性密碼認證的確認
        [ActionName("setSkipVerifyAllPass")]
        [HttpPost]
        [SystemMaintenanceFilter]
        public IHttpActionResult SetSkipVerifyAllPass([FromBody] SetVerifyAllPassRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.SetSkipVerifyAllPass(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.15 登入拿取Token及權限
        //1.15 User Tel Login 登入拿取Token及權限
        [ActionName("userTelLogin")]
        [HttpPost]
        [DeviceHashActionFilter]
        [SystemMaintenanceFilter]
        public IHttpActionResult UserTelLogin([FromBody] UserTelLoginRt pRt) {
            //string token = string.Empty;
            //if (Request.Headers.Authorization != null) {
            //    token = Request.Headers.Authorization.Parameter;
            //} else {
            //    token = pRt.pToken;
            //}
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.UserTelLogin(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.16 獲取場館列表
        //1.16 Get Company List 獲取場館列表
        [ActionName("getCompanyList")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetCompanyList([FromBody] GetCompanyListRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetCompanyList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.17 設置戶口配置權限 [APPS管理選單]
        //1.17 Set Agent Config Permission 設置戶口配置權限 [APPS管理選單]
        [ActionName("setAgentConfigPermission")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult SetAgentConfigPermission([FromBody] SetAgentConfigPermissionRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.SetAgentConfigPermission(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.18 獲取戶口帳戶資料 (按搜索戶口)
        //1.18 Get Agent Info By AgentCodeIn 獲取戶口帳戶資料 (按搜索戶口)
        [ActionName("getAgentInfoByAgentCodeIn")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAgentInfoByAgentCodeIn([FromBody] GetAgentInfoByAgentCodeInRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentInfoByAgentCodeIn(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.19 設置戶口接受Apps協議
        //1.19 Set Accept The App Agreement 設置戶口接受Apps協議
        [ActionName("setAcceptAppAgreement")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult SetAcceptAppAgreement([FromBody] SetAcceptAppAgreementRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.SetAcceptAppAgreement(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.20 獲取最新登錄的最新資料
        //1.20 Get Latest Login Info  獲取最新登錄的最新資料
        [ActionName("getLatestLoginInfo")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetLatestLoginInfo([FromBody] GetLatestLoginInfoRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetLatestLoginInfo(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.22 二維碼激活戶口
        //1.22 Agent Active Account By QRCode 二維碼激活戶口
        [ActionName("userActiveAccountByQRCode")]
        [HttpPost]
        [SystemMaintenanceFilter]
        public IHttpActionResult UserActiveAccountByQRCode([FromBody] FinAppUserActiveAccountByQRCodeRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.UserActiveAccountByQRCode(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.23 登出電話戶口及取消JWT Token
        //1.23 Logout and expire current JWT Token 登出電話戶口及取消JWT Token
        [ActionName("logoutAndExpireCurrentJWTToken")]
        [HttpPost]
        [SystemMaintenanceFilter]
        public IHttpActionResult LogoutAndExpireCurrentJWTToken([FromBody] LogoutAndExpireCurrentJWTTokenRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.LogoutAndExpireCurrentJWTToken(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.24 戶口密碼認證
        //1.24 Account Password Verify 戶口密碼認證
        [ActionName("accountPasswordVerify")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppTokenExtendFilter]
        public IHttpActionResult AccountPasswordVerify([FromBody] AccountPasswordVerifyRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.AccountPasswordVerify(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.25 延長戶口密碼已認證有效時間
        //1.25 Extend TimeSpan of Verified Account Password  延長戶口密碼已認證有效時間
        [ActionName("extendTimeSpanOfVerifiedAcPwd")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult ExtendTimeSpanOfVerifiedAcPwd([FromBody] ExtendTimeSpanOfVerifiedAcPwdRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.ExtendTimeSpanOfVerifiedAcPwd(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.26 設置戶口登錄App設定
        //1.26 Set Login App Settings 設置戶口登錄設定
        [ActionName("setLoginAppSettings")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult SetLoginAppSettings([FromBody] SetLoginAppSettingsRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.SetLoginAppSettings(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.27 獲取戶口登錄App設定
        //1.27 Get Login App Settings 獲取戶口登錄設定
        [ActionName("getLoginAppSettings")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetLoginAppSettings([FromBody] GetLoginAppSettingsRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetLoginAppSettings(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.28 核對戶口JWT Token
        //1.28 Validate JWT Tokwn 核對戶口JWT Token
        [ActionName("validateJwtToken")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult ValidateJwtToken([FromBody] ValidateeJwtTokenRt pRt) {
            ValidateeJwtTokenRp _rp = new ValidateeJwtTokenRp();
            return Ok(_rp);
        }
        #endregion

        #region 1.29 查詢戶口密碼認證狀態
        //1.29 Get Account Password Verify Status 查詢戶口密碼認證狀態
        [ActionName("getAccountPasswordVerifyStatus")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAccountPasswordVerifyStatus([FromBody] GetAccountPasswordVerifyStatusRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAccountPasswordVerifyStatus(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.30 查詢戶口密碼認證狀態
        //1.30 Get IVR Status 查詢交易密碼認證狀態
        [ActionName("checkIVRStatus")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult CheckIVRStatus([FromBody] FinAppGetIVRStatusRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.CheckIVRStatus(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.31 檢查交易密碼
        //1.31 Check IVR Password 檢查交易密碼
        [ActionName("checkIVRPwd")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult CheckIVRPwd([FromBody] FinAppCheckIVRPwdRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.CheckIVRPwd(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.32 設置交易密碼輸入提示短訊
        //1.32 Set SMS IVR Input 設置交易密碼輸入提示短訊
        [ActionName("setSMSIVRInput")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult SetSMSIVRInput([FromBody] FinAppSetSMSIVRInputRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.SetSMSIVRInput(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.33 查詢戶口權限
        //1.33 Get Agent Permission 查詢戶口權限
        [ActionName("getAgentPermission")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult GetAgentPermission([FromBody] GetAgentPermissionRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentPermission(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 2.1 訊息功能-訊息組別及項目
        //2.1 Get SMS Group Options List 訊息功能-訊息組別及項目
        [ActionName("getSMSGroupOptionsList")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetSMSGroupOptionsList([FromBody] GetSMSGroupOptionsListRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetSMSGroupOptionsList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 2.2 訊息功能-訊息列表 (可過濾內容)
        //2.2 Get Agent SMS By Tel With Filter 訊息功能-訊息列表 (可過濾內容)
        [ActionName("getAgentSMSByTelWithFilter")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAgentSMSByTelWithFilter([FromBody] GetAgentSMSByTelWithFilterRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentSMSByTelWithFilter(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 2.3 訊息功能-訊息詳情 (可過濾內容)
        //2.3 Get Agent SMS By CompNo With Filter 訊息功能-訊息詳情  (可過濾內容)
        [ActionName("getAgentSMSByCompNoWithFilter")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAgentSMSByCompNoWithFilter([FromBody] GetAgentSMSByCompNoWithFilterRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentSMSByCompNoWithFilter(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 2.4 訊息功能-設置已讀訊息
        //2.4 Set SMS Read By MessageId 訊息功能-設置已讀訊息
        [ActionName("setSMSReadByMessageId")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult SetSMSReadByMessageId([FromBody] SetSMSReadByMessageIdRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.SetSMSReadByMessageId(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 2.5 訊息功能-獲取未讀訊息總數
        //2.5 Get SMS Total Unread By Tel 訊息功能-獲取未讀訊息總數
        [ActionName("getSMSTotUnreadByTel")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetSMSTotUnreadByTel([FromBody] GetSMSTotUnreadByTelRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetSMSTotUnreadByTel(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 2.6 訊息功能-訊息內容
        //2.6 Get Agent SMS By MessageId  訊息功能-訊息內容
        [ActionName("getAgentSMSByMessageId")]
        [HttpPost]
        public IHttpActionResult GetAgentSMSByMessageId([FromBody] GetAgentSMSByMessageIdRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentSMSByMessageId(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 2.7 訊息功能-全部訊息詳情
        //2.7 Get All SMS By CompNo 訊息功能-全部訊息詳情
        [ActionName("getAllSMSByCompNo")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAllSMSByCompNo([FromBody] GetAllSMSByCompNoRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAllSMSByCompNo(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 2.8 訊息功能-全部訊息詳情 (最新十條和未讀加上下五條)
        //2.8 Get Latest And Unread SMS 訊息功能-全部訊息詳情 (最新十條和未讀加上下五條)
        [ActionName("getLatestAndUnreadSMS")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetLatestAndUnreadSMS([FromBody] GetLatestAndUnreadSMSRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetLatestAndUnreadSMS(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 2.9 訊息功能-設置已讀訊息 (按場館)
        //2.9 Set SMS As Read By CompNo 訊息功能-設置已讀訊息 (按場館)
        [ActionName("setSMSReadByCompNo")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult SetSMSReadByCompNo([FromBody] SetSMSReadByCompNoRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.SetSMSReadByCompNo(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 2.10 訊息功能-全部訊息詳情 (上下五條)
        //2.10 Get Ten Messages By MessageId 訊息功能-全部訊息詳情 (上下五條)
        [ActionName("getTenMessageByMessageId")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetTenMessageByMessageId([FromBody] GetTenMessageByMessageIdRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetTenMessageByMessageId(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 2.11 訊息功能-訊息列表詳情 (可過濾內容)
        //2.11 Get Agent SMS By Tel With Filter Detail 訊息功能-訊息列表詳情 (可過濾內容)
        [ActionName("getAgentSMSByTelWithFilterDtl")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAgentSMSByTelWithFilterDtl([FromBody] GetAgentSMSByTelWithFilterDtlRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentSMSByTelWithFilterDtl(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 3.1 轉賬-戶口存卡結餘
        //3.1 Get Agent StoreCashChip 轉賬-戶口存卡結餘
        [ActionName("getAgentStoreCashChip")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAgentStoreCashChip([FromBody] GetAgentStoreCashChipRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentStoreCashChip(pRt);

            return Ok(_rp);
        }
        #endregion

        #region 3.2 轉賬-戶口地區存卡結餘
        //3.2 Get Agent Store Cash Chip By Location 轉賬-戶口地區存卡結餘
        [ActionName("getAgentStoreCashChipByLocation")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAgentStoreCashChipByLocation([FromBody] GetAgentStoreCashChipByLocationRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentStoreCashChipByLocation(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 3.3 轉賬-轉帳詳情
        //3.3 Get Transfer Centre Detail 轉賬-轉帳詳情
        [ActionName("getTransferCentreDetail")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetTransferCentreDetail([FromBody] GetTransferCentreDetailRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetTransferCentreDetail(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 3.4 轉賬-轉帳預覽
        //3.4 Get Transfer Preview 轉賬-轉帳預覽
        [ActionName("getTransferPreview")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetTransferPreview([FromBody] GetTransferPreviewRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetTransferPreview(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 3.5 轉帳-我的好友
        //3.5 Get Agent Friend Lst 轉帳-我的好友
        [ActionName("getAgentFriendLst")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAgentFriendLst([FromBody] GetAgentFriendLstRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentFriendLst(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 3.6 轉帳-新增好友
        //3.6 Set Agent Friend Lst 轉帳-新增好友
        [ActionName("setAgentFriendLst")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult SetAgentFriendLst([FromBody] SetAgentFriendLstRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.SetAgentFriendLst(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 3.7 轉帳-刪除好友
        //3.7 Remove Agent Friend Lst 轉帳-刪除好友
        [ActionName("removeAgentFriendLst")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult RemoveAgentFriendLst([FromBody] RemoveAgentFriendLstRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.RemoveAgentFriendLst(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 3.8 轉帳-戶口歷史
        //3.8 Get Transfer Centre Account History 轉帳-戶口歷史
        [ActionName("getTransferCentreAccHistory")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetTransferCentreAccHistory([FromBody] GetTransferCentreAccHistoryRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetTransferCentreAccHistory(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 3.9 轉帳-獲取戶口帳戶列表 (連好友關係)
        //3.9 Get Agent Account with friends relationship List 轉帳-獲取戶口帳戶列表 (連好友關係)
        [ActionName("getAgentAccWithFrdRelList")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAgentAccWithFrdRelList([FromBody] GetAgentAccWithFrdRelListRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentAccWithFrdRelList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 3.10 轉帳-刪除戶口歷史
        //3.10 Set Cancel Transfer Centre Account History 轉帳-刪除戶口歷史
        [ActionName("setCancelTransferCentreAccHistory")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult SetCancelTransferCentreAccHistory([FromBody] SetCancelTransferCentreAccHistoryRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.SetCancelTransferCentreAccHistory(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 4.1 私密帳戶-獲取私密帳戶配置權限[APPS管理選單]
        //4.1 Get Private Account Config Permission 私密帳戶-獲取私密帳戶配置權限[APPS管理選單]
        [ActionName("getPrivateAccConfigPermission")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetPrivateAccConfigPermission([FromBody] GetPrivateAccConfigPermissionRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetPrivateAccConfigPermission(pRt);
            return Ok(_rp);
        }
        #endregion


        #region 6.1 報表-借貸現況表
        //6.1 Get Marker Report  報表-借貸現況表
        [ActionName("getReportMarker")]
        [HttpPost]
        [SystemMaintenanceFilter]
        public IHttpActionResult GetReportMarker([FromBody] GetReportMarkerRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetReportMarker(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 6.2 報表-借貸提存表
        //6.2 Get Marker Tran Report  報表-借貸提存表
        [ActionName("getReportMarkerTran")]
        [HttpPost]
        [SystemMaintenanceFilter]
        public IHttpActionResult GetReportMarkerTran([FromBody] GetReportMarkerTranRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetReportMarkerTran(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 6.3 報表-存碼細數表
        //6.3 Get Store Report  報表-存碼細數表
        [ActionName("getReportStore")]
        [HttpPost]
        [SystemMaintenanceFilter]
        public IHttpActionResult GetReportStore([FromBody] GetReportStoreRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetReportStore(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 6.4 報表-轉碼總數表
        //6.4 Get Rolling Summary Report  報表-轉碼總數表
        [ActionName("getReportRollingSummary")]
        [HttpPost]
        [SystemMaintenanceFilter]
        public IHttpActionResult GetReportRollingSummary([FromBody] GetReportRollingSummaryRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetReportRollingSummary(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 6.5 報表-轉碼細數表
        //6.5 Get Rolling Detail Report  報表-轉碼細數表
        [ActionName("getReportRollingDetail")]
        [HttpPost]
        [SystemMaintenanceFilter]
        public IHttpActionResult GetReportRollingDetail([FromBody] GetReportRollingDetailRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetReportRollingDetail(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 6.6 報表-消費報表
        //6.6 Get Expenses Report  報表-消費報表
        [ActionName("getReportExpense")]
        [HttpPost]
        [SystemMaintenanceFilter]
        public IHttpActionResult GetReportExpense([FromBody] GetReportExpenseRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetReportExpense(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 6.7 報表-出糧報表
        //6.7 Get Commission Report   報表-出糧報表
        [ActionName("getReportCommission")]
        [HttpPost]
        [SystemMaintenanceFilter]
        public IHttpActionResult GetReportCommission([FromBody] GetReportCommissionRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetReportCommission(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 6.8 報表-借貸現況表
        //6.8 Send Marker Report  報表-借貸現況表
        [ActionName("sendReportMarker")]
        [HttpPost]
        [SystemMaintenanceFilter]
        public IHttpActionResult SendReportMarker([FromBody] GetReportMarkerRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();

            var _sendReportRt = new SendReportRt() {
                pChatRoomId = pRt.pChatRoomId,
                pReportType = "RMARKERRPT",
                pUserExternalId = pRt.pUserRid,
                pMessage = "START",
            };
            _dao.SendReportMessage(_sendReportRt, null);
            Task.Factory.StartNew(() => {
                try {
                    var _rp = _dao.GetReportMarker(pRt);
                    if (_rp.RtnArr.Length == 0) {
                        _sendReportRt.pMessage = "FAIL";
                        _dao.SendReportMessage(_sendReportRt, null);
                    } else {
                        _sendReportRt.pRtnArr = _rp.RtnArr;
                        _dao.SendReport(_sendReportRt);
                    }
                } catch (Exception _ex) {
                    _sendReportRt.pMessage = "FAIL";
                    _dao.SendReportMessage(_sendReportRt, _ex);
                }
            });


            var _sendReportRp = new SendReportRp();
            return Ok(_sendReportRp);
        }
        #endregion

        #region 6.9 報表-借貸提存表
        //6.9 Send Marker Tran Report  報表-借貸提存表
        [ActionName("sendReportMarkerTran")]
        [HttpPost]
        [SystemMaintenanceFilter]
        public IHttpActionResult SendReportMarkerTran([FromBody] GetReportMarkerTranRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();

            var _sendReportRt = new SendReportRt() {
                pChatRoomId = pRt.pChatRoomId,
                pReportType = "RMARKERTRANRPT",
                pUserExternalId = pRt.pUserRid,
                pMessage = "START",
            };
            _dao.SendReportMessage(_sendReportRt, null);
            Task.Factory.StartNew(() => {
                try {
                    var _rp = _dao.GetReportMarkerTran(pRt);
                    if (_rp.RtnArr.Length == 0) {
                        _sendReportRt.pMessage = "FAIL";
                        _dao.SendReportMessage(_sendReportRt, null);
                    } else {
                        _sendReportRt.pRtnArr = _rp.RtnArr;
                        _dao.SendReport(_sendReportRt);
                    }
                } catch (Exception _ex) {
                    _sendReportRt.pMessage = "FAIL";
                    _dao.SendReportMessage(_sendReportRt, _ex);
                }
            });

            var _sendReportRp = new SendReportRp();
            return Ok(_sendReportRp);
        }
        #endregion

        #region 6.10 報表-存碼細數表
        //6.10 Send Store Report  報表-存碼細數表
        [ActionName("sendReportStore")]
        [HttpPost]
        [SystemMaintenanceFilter]
        public IHttpActionResult SendReportStore([FromBody] GetReportStoreRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();

            var _sendReportRt = new SendReportRt() {
                pChatRoomId = pRt.pChatRoomId,
                pReportType = "CHIPSTORE1RPT",
                pUserExternalId = pRt.pUserRid,
                pMessage = "START",
            };
            _dao.SendReportMessage(_sendReportRt, null);
            Task.Factory.StartNew(() => {
                try {
                    var _rp = _dao.GetReportStore(pRt);
                    if (_rp.RtnArr.Length == 0) {
                        _sendReportRt.pMessage = "FAIL";
                        _dao.SendReportMessage(_sendReportRt, null);
                    } else {
                        _sendReportRt.pRtnArr = _rp.RtnArr;
                        _dao.SendReport(_sendReportRt);
                    }
                } catch (Exception _ex) {
                    _sendReportRt.pMessage = "FAIL";
                    _dao.SendReportMessage(_sendReportRt, _ex);
                }
            });

            var _sendReportRp = new SendReportRp();
            return Ok(_sendReportRp);
        }
        #endregion

        #region 6.11 報表-轉碼總數表
        //6.11 Send Rolling Summary Report  報表-轉碼總數表
        [ActionName("sendReportRollingSummary")]
        [HttpPost]
        [SystemMaintenanceFilter]
        public IHttpActionResult SendReportRollingSummary([FromBody] GetReportRollingSummaryRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();

            var _sendReportRt = new SendReportRt() {
                pChatRoomId = pRt.pChatRoomId,
                pReportType = "ROLLING1RPT",
                pUserExternalId = pRt.pUserRid,
                pMessage = "START",
            };
            _dao.SendReportMessage(_sendReportRt, null);
            Task.Factory.StartNew(() => {
                try {
                    var _rp = _dao.GetReportRollingSummary(pRt);
                    if (_rp.RtnArr.Length == 0) {
                        _sendReportRt.pMessage = "FAIL";
                        _dao.SendReportMessage(_sendReportRt, null);
                    } else {
                        _sendReportRt.pRtnArr = _rp.RtnArr;
                        _dao.SendReport(_sendReportRt);
                    }
                } catch (Exception _ex) {
                    _sendReportRt.pMessage = "FAIL";
                    _dao.SendReportMessage(_sendReportRt, _ex);
                }
            });

            var _sendReportRp = new SendReportRp();
            return Ok(_sendReportRp);
        }
        #endregion

        #region 6.12 報表-轉碼細數表
        //6.12 Send Rolling Detail Report  報表-轉碼細數表
        [ActionName("sendReportRollingDetail")]
        [HttpPost]
        [SystemMaintenanceFilter]
        public IHttpActionResult SendReportRollingDetail([FromBody] GetReportRollingDetailRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();

            var _sendReportRt = new SendReportRt() {
                pChatRoomId = pRt.pChatRoomId,
                pReportType = "Rolling2",
                pUserExternalId = pRt.pUserRid,
                pMessage = "START",
            };
            _dao.SendReportMessage(_sendReportRt, null);
            Task.Factory.StartNew(() => {
                try {
                    var _rp = _dao.GetReportRollingDetail(pRt);
                    if (_rp.RtnArr.Length == 0) {
                        _sendReportRt.pMessage = "FAIL";
                        _dao.SendReportMessage(_sendReportRt, null);
                    } else {
                        _sendReportRt.pRtnArr = _rp.RtnArr;
                        _dao.SendReport(_sendReportRt);
                    }
                } catch (Exception _ex) {
                    _sendReportRt.pMessage = "FAIL";
                    _dao.SendReportMessage(_sendReportRt, _ex);
                }
            });

            var _sendReportRp = new SendReportRp();
            return Ok(_sendReportRp);
        }
        #endregion

        #region 6.13 報表-消費報表
        //6.13 Send Expenses Report  報表-消費報表
        [ActionName("sendReportExpense")]
        [HttpPost]
        [SystemMaintenanceFilter]
        public IHttpActionResult SendReportExpense([FromBody] GetReportExpenseRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();

            var _sendReportRt = new SendReportRt() {
                pChatRoomId = pRt.pChatRoomId,
                pReportType = "rExpenseTranKioskReport",
                pUserExternalId = pRt.pUserRid,
                pMessage = "START",
            };
            _dao.SendReportMessage(_sendReportRt, null);
            Task.Factory.StartNew(() => {
                try {
                    var _rp = _dao.GetReportExpense(pRt);
                    if (_rp.RtnArr.Length == 0) {
                        _sendReportRt.pMessage = "FAIL";
                        _dao.SendReportMessage(_sendReportRt, null);
                    } else {
                        _sendReportRt.pRtnArr = _rp.RtnArr;
                        _dao.SendReport(_sendReportRt);
                    }
                } catch (Exception _ex) {
                    _sendReportRt.pMessage = "FAIL";
                    _dao.SendReportMessage(_sendReportRt, _ex);
                }
            });

            var _sendReportRp = new SendReportRp();
            return Ok(_sendReportRp);
        }
        #endregion

        #region 6.14 報表-出糧報表
        //6.14 Send Commission Report   報表-出糧報表
        [ActionName("sendReportCommission")]
        [HttpPost]
        [SystemMaintenanceFilter]
        public IHttpActionResult SendReportCommission([FromBody] GetReportCommissionRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();

            var _sendReportRt = new SendReportRt() {
                pChatRoomId = pRt.pChatRoomId,
                pReportType = "rSalarySummary",
                pUserExternalId = pRt.pUserRid,
                pMessage = "START",
            };
            _dao.SendReportMessage(_sendReportRt, null);
            Task.Factory.StartNew(() => {
                try {
                    var _rp = _dao.GetReportCommission(pRt);
                    if (_rp.RtnArr.Length == 0) {
                        _sendReportRt.pMessage = "FAIL";
                        _dao.SendReportMessage(_sendReportRt, null);
                    } else {
                        _sendReportRt.pRtnArr = _rp.RtnArr;
                        _dao.SendReport(_sendReportRt);
                    }
                } catch (Exception _ex) {
                    _sendReportRt.pMessage = "FAIL";
                    _dao.SendReportMessage(_sendReportRt, _ex);
                }
            });

            var _sendReportRp = new SendReportRp();
            return Ok(_sendReportRp);
        }
        #endregion

        #region 7.1 戶口概況 [折算成HKD]
        //7.1 Get Agent Summary In HKD 戶口概況 [折算成HKD]
        [ActionName("getAgentSummaryInHKD")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAgentSummaryInHKD([FromBody] GetAgentSummaryInHKDRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentSummaryInHKD(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 7.2 戶口概況-戶口總貸款 [折算成HKD]
        //7.2 Get Agent Marker In HKD  戶口概況-戶口總貸款 [折算成HKD]
        [ActionName("getAgentMarkerInHKD")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAgentMarkerInHKD([FromBody] GetAgentMarkerInHKDRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentMarkerInHKD(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 7.3 戶口概況-戶口轉碼/戶口上下數
        //7.3 Get Agent Summary List 戶口概況-戶口轉碼/戶口上下數
        [ActionName("getAgentSummaryList")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAgentSummaryList([FromBody] GetAgentSummaryListRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentSummaryList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 7.4 戶口概況(概覽) [折算成HKD]
        //7.4 Get Agent Summary Total in HKD 戶口概況(概覽) [折算成HKD]
        [ActionName("getAgentSummaryTotalInHKD")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAgentSummaryTotalInHKD([FromBody] GetAgentSummaryTotalInHKDRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentSummaryTotalInHKD(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 7.5 戶口概況-戶口轉碼/戶口上下數(詳情)
        //7.5 Get Agent Summary Detail 戶口概況-戶口轉碼/戶口上下數(詳情)
        [ActionName("getAgentSummaryDetail")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAgentSummaryDetail([FromBody] GetAgentSummaryDetailRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentSummaryDetail(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 7.6 戶口概況-獲取戶口(會員卡)二維碼
        //7.6 Get Agent QR Code 戶口概況-獲取戶口(會員卡)二維碼
        [ActionName("getAgentQRCode")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAgentQRCode([FromBody] GetAgentQRCodeRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentQRCode(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 7.7 戶口概況-戶口消費明細
        //7.7 Get Agent Expense Detail 戶口概況-戶口消費明細
        [ActionName("getAgentExpenseDetail")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAgentExpenseDetail([FromBody] GetAgentExpenseDetailRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentExpenseDetail(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 7.8 戶口概況-戶口積分/消費概況
        //7.8 Get Agent Point 戶口概況-戶口積分/消費概況
        [ActionName("getAgentPoint")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAgentPoint([FromBody] GetAgentPointRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentPoint(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 7.9 戶口概況-戶口(本月)積分明細
        //7.9 Get Agent Current Month Detail Summary 戶口概況-戶口(本月)積分明細
        [ActionName("getAgentPointDtlByMth")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAgentPointDtlByMth([FromBody] GetAgentPointDtlByMthRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentPointDtlByMth(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 7.10 戶口概況-戶口(累計)積分狀況明細
        //7.10 Get Agent B/F Point Detail Summary  戶口概況-戶口(累計)積分狀況明細
        [ActionName("getAgentBFPointSummary")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAgentBFPointSummary([FromBody] GetAgentBFPointSummaryRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentBFPointSummary(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 7.11 戶口概況-戶口欠前消費明細 
        //7.11 Get Agent B/F Expense Detail Summary  戶口概況-戶口欠前消費明細 
        [ActionName("getAgentBFExpenseSummary")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAgentBFExpenseSummary([FromBody] GetAgentBFExpenseSummaryRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentBFExpenseSummary(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 7.12 戶口概況-戶口總回贈 (上月/本月)
        //7.12  Get Agent total commission 戶口概況-戶口總回贈 (上月/本月)
        [ActionName("getAgentTotCommission")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAgentTotCommission([FromBody] GetAgentTotCommissionRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentTotCommission(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 7.13 戶口概況-戶口總回贈明細 (上月/本月)
        //7.13  Get Agent total commission detail 戶口概況-戶口總回贈明細 (上月/本月)
        [ActionName("getAgentTotCommissionDtl")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAgentTotCommissionDtl([FromBody] GetAgentTotCommissionDtlRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentTotCommissionDtl(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 8.1 戶口股本
        //8.1 Get Agent Capital 戶口股本
        [ActionName("getAgentCapital")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAgentCapital([FromBody] GetAgentCapitalRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentCapital(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 9.1 戶口動態
        //9.1 Get Agent In House Summary  戶口動態
        [ActionName("getAgentInHouseSummary")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAgentInHouseSummary([FromBody] GetAgentInHouseSummaryRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentInHouseSummary(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 9.2 戶口動態-貴賓廳
        //9.2 Get Agent In House Summary By Cage  戶口動態-貴賓廳
        [ActionName("getAgentInHouseSummaryByCage")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAgentInHouseSummaryByCage([FromBody] GetAgentInHouseSummaryByCageRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentInHouseSummaryByCage(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 10.1 戶口貸款
        //10.1 Get Agent Marker Summary  戶口貸款
        [ActionName("getAgentMarkerSummary")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAgentMarkerSummary([FromBody] GetAgentMarkerSummaryRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentMarkerSummary(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 10.2 戶口貸款-貸款/過期貸款明細
        //10.2 Get Agent Marker Detail by Type  戶口貸款-貸款/過期貸款明細
        [ActionName("getAgentMarkerDetailByType")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAgentMarkerDetailByType([FromBody] GetAgentMarkerDetailByTypeRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentMarkerDetailByType(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 10.3 戶口貸款-凍結貸款明細
        //10.3 Get Freeze Marker Detail  戶口貸款-凍結貸款明細
        [ActionName("getFreezeMarkerDtl")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetFreezeMarkerDtl([FromBody] GetFreezeMarkerDtlRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetFreezeMarkerDtl(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 10.4 戶口貸款-罰息明細
        //10.4 Get Agent Penalty Detail  戶口貸款-罰息明細
        [ActionName("getPenaltyDetail")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetPenaltyDetail([FromBody] GetPenaltyDetailRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetPenaltyDetail(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 11.1 戶口存款
        //11.1 Get Agent Bal 戶口存款
        [ActionName("getAgentBal")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAgentBal([FromBody] GetAgentBalRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentBal(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 11.2 戶口存款-存款結餘
        //11.2 Get Agent Chip Tran Detail 戶口存款-存款結餘
        [ActionName("getAgentChipTranDetail")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAgentChipTranDetail([FromBody] GetAgentChipTranDetailRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentChipTranDetail(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 13.1 戶口交易-設置戶口交易服務
        //13.1 Set Live Pit Request  戶口交易-設置戶口交易服務
        [ActionName("setLivePitRequest")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult SetLivePitRequest([FromBody] SetLivePitRequestRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.SetLivePitRequest(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 13.2 戶口交易-取消戶口交易服務
        //13.2 Cancel Live Pit Request  戶口交易-取消戶口交易服務
        [ActionName("cancelLivePitRequest")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult CancelLivePitRequest([FromBody] CancelLivePitRequestRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.CancelLivePitRequest(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 13.3 戶口交易-獲取戶口交易服務列表
        //13.3 Get Live Pit Request List  戶口交易-獲取戶口交易服務列表
        [ActionName("getLivePitRequestList")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetLivePitRequestList([FromBody] GetLivePitRequestListRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetLivePitRequestList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 13.4 戶口交易-獲取戶口交易服務詳情
        //13.4 Get Live Pit Request Detail  戶口交易-獲取戶口交易服務詳情
        [ActionName("getLivePitRequestDtl")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetLivePitRequestDtl([FromBody] GetLivePitRequestDtlRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetLivePitRequestDtl(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 13.5 戶口交易-獲取戶口預約服務列表
        //13.5 Get Appointment Pit Request Service List 戶口交易-獲取戶口預約服務列表
        [ActionName("getAppointmentPitRequestList")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAppointmentPitRequestList([FromBody] GetAppointmentPitRequestListRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAppointmentPitRequestList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 13.6 戶口交易-獲取戶口預約服務詳情
        //13.6 Get Appointment Pit Request Detail 戶口交易-獲取戶口預約服務詳情
        [ActionName("getAppointmentPitRequestDtl")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAppointmentPitRequestDtl([FromBody] GetAppointmentPitRequestDtlRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAppointmentPitRequestDtl(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 13.7 戶口交易-取消戶口預約服務
        //13.7 Set Cancel Appointment Pit Request  戶口交易-取消戶口預約服務
        [ActionName("setCancelAppointmentPitRequest")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult SetCancelAppointmentPitRequest([FromBody] SetCancelAppointmentPitRequestRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.SetCancelAppointmentPitRequest(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 13.8 戶口交易-獲取生效中戶口預約服務列表
        //13.8 Get Active Appointment Pit Request Service List 戶口交易-獲取生效中戶口預約服務列表
        [ActionName("getActiveAppointmentPitRequestList")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetActiveAppointmentPitRequestList([FromBody] GetActiveAppointmentPitRequestListRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetActiveAppointmentPitRequestList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 14.1 實時包房-獲取貴賓廳賭枱列表
        //14.1 Get Table Tran List 實時包房-獲取貴賓廳賭枱列表
        [ActionName("getTableTranList")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetTableTranList([FromBody] GetTableTranListRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetTableTranList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 14.2 實時包房-獲取貴賓廳列表
        //14.2 Get Table Summary 實時包房-獲取貴賓廳列表
        [ActionName("getTableSummary")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetTableSummary([FromBody] GetTableSummaryRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetTableSummary(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 14.3 實時包房-獲取貴賓廳列表/貴賓廳賭枱列表 圖
        //14.3 Get Table Image By Key 實時包房-獲取貴賓廳列表/貴賓廳賭枱列表 圖
        [ActionName("GetImageByKey")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetImageByKey([FromBody] GetImageByKeyRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetImageByKey(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.1 [BO] 獲取戶口的電話列表
        //Refer to FinanceInternalController
        #endregion

        #region 15.2 [BO] 新增或修改戶口電話綁定手機
        //Refer to FinanceInternalController
        #endregion

        #region 15.3 [BO] 獲取戶口搜索結果
        //Refer to FinanceInternalController
        #endregion

        #region 15.4 [BO] 獲取電話區號列表
        //Refer to FinanceInternalController
        #endregion

        #region 15.5 [BO] 停用/啟用戶口電話號碼
        ///15.7 Set Agent Tel SysStatus [BO] 停用/啟用戶口電話號碼
        //Refer to FinanceInternalController
        #endregion

        #region 15.6 [BO] 登出戶口電話號碼
        //Refer to FinanceInternalController
        #endregion

        #region 15.7 [BO] 獲取電話登入設備列表
        //Refer to FinanceInternalController
        #endregion

        #region 15.8 [BO] 獲取戶口的電話詳情
        //Refer to FinanceInternalController
        #endregion

        #region 15.9 [BO] 設置戶口登錄需要兩步驗證 
        //Refer to FinanceInternalController
        #endregion

        #region 15.10 [BO] 獲取戶口查數易賬戶記錄 
        //Refer to FinanceInternalController
        #endregion

        #region 15.11 [BO] 設置戶口查數易賬戶記錄 
        //Refer to FinanceInternalController
        #endregion

        #region 15.12 [BO]  獲取戶口電話鎖定狀態
        //Refer to FinanceInternalController
        #endregion

        #region 15.13 [BO] 帳房員工資料
        //Refer to FinanceInternalController
        #endregion

        #region 15.14 [BO] 帳房登入
        //Refer to FinanceInternalController
        #endregion

        #region 15.15 [BO] 電話操作 - 解鎖
        //Refer to FinanceInternalController
        #endregion

        #region 15.16 [BO] 電話操作 - 臨時驗證碼
        //Refer to FinanceInternalController
        #endregion

        #region 15.17 [BO] 獲取戶口的電話列表 - 授權身份列表
        //Refer to FinanceInternalController
        #endregion

        #region 15.18 [BO] 帳房登入密碼加密版
        //Refer to FinanceInternalController
        #endregion

        #region 17.1 下線管理-下線貸款
        //17.1 Get Sub Agent Marker 下線管理-下線貸款
        [ActionName("getSubAgentMarkerDetail")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetSubAgentMarkerDetail([FromBody] GetSubAgentMarkerDetailRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetSubAgentMarkerDetail(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 17.2 下線管理-下線轉碼
        //17.2 Get Sub Agent Rolling 下線管理-下線轉碼
        [ActionName("getSubAgentRollingDetail")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetSubAgentRollingDetail([FromBody] GetSubAgentRollingDetailRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetSubAgentRollingDetail(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 17.3 下線管理-下線收益/共通積分/永利積分
        //17.3 Get Sub Agent Commission 下線管理-下線收益/共通積分/永利積分
        [ActionName("getSubAgentCommission")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetSubAgentCommission([FromBody] GetSubAgentCommissionRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetSubAgentCommission(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 17.4 下線管理-管理列表 [依類型]
        //17.4 Get Sub Agent Latest List 下線管理-下線管理列表 [依類型]
        [ActionName("getSubAgentLatestList")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetSubAgentLatestList([FromBody] GetSubAgentLatestListRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetSubAgentLatestList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 17.5 下線管理-下線戶口資料
        //17.5 Get Sub Agent Info 下線管理-下線戶口資料
        [ActionName("getSubAgentInfo")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetSubAgentInfo([FromBody] GetSubAgentInfoRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetSubAgentInfo(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 17.6 下線管理-下線戶口資料-批額資料
        //17.6 Get Sub Agent Credit 下線管理-下線戶口資料-批額資料
        [ActionName("getSubAgentCredit")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetSubAgentCredit([FromBody] GetSubAgentCreditRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetSubAgentCredit(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 17.7 下線管理–下線戶口資料–最近3個月轉碼
        //17.7 Get Sub Agent Rolling By Months 下線管理–下線戶口資料–最近3個月轉碼
        [ActionName("getSubAgentRollingByMonths")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetSubAgentRollingByMonths([FromBody] GetSubAgentRollingByMonthsRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetSubAgentRollingByMonths(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 17.8 下線管理-下線列表
        //17.8 Get Sub Agent Level Info 下線管理-下線列表
        [ActionName("getSubAgentLevelInfo")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetSubAgentLevelInfo([FromBody] GetSubAgentLevelInfoRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetSubAgentLevelInfo(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 17.9 下線管理-下線收益(詳情)
        //17.9 Get Sub Agent Comm Detail 下線管理-下線收益(詳情)
        [ActionName("getSubAgentCommDetail")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetSubAgentCommDetail([FromBody] GetSubAgentCommDetailRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetSubAgentCommDetail(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 17.10 下線管理-總批額
        //17.10 Get Sub Agent Credit Total 下線管理-總批額
        [ActionName("getSubAgentCreditTotal")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetSubAgentCreditTotal([FromBody] GetSubAgentCreditTotalRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetSubAgentCreditTotal(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 17.11 下線管理-下線最新記錄
        //17.11 Get Sub Agent Latest Records 下線管理-下線最新記錄
        [ActionName("getSubAgentLatestRecords")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetSubAgentLatstRecords([FromBody] GetSubAgentLatestRecordsRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetSubAgentLatestRecords(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 17.12 下線管理-下線貸款/下線轉碼/下線收益(詳情)
        //17.12 Get Sub Agent Info Dtl By Type 下線管理-下線貸款/下線轉碼/下線收益(詳情)
        [ActionName("getSubAgentInfoDtlByType")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetSubAgentInfoDtlByType([FromBody] GetSubAgentInfoDtlByTypeRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetSubAgentInfoDtlByType(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 17.13 下線管理-下線貸款/下線轉碼/下線收益(總數)
        //17.13 Get Sub Agent Info By Type 下線管理-下線貸款/下線轉碼/下線收益(總數)
        [ActionName("getSubAgentInfoByType")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetSubAgentInfoByType([FromBody] GetSubAgentInfoByTypeRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetSubAgentInfoByType(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 17.14 下線管理-概覽
        //17.14 Get Sub Agent Summary 下線管理-概覽
        [ActionName("getSubAgentSummary")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetSubAgentSummary([FromBody] GetSubAgentSummaryRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetSubAgentSummary(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 18.1 意見箱-提交意見
        //18.1 Add App Opinion 意見箱-提交意見
        [ActionName("addAppOpinion")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult AddAppOpinion([FromBody] AddAppOpinionRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.AddAppOpinion(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 19.1 廣告-獲取首頁廣告
        //19.1 Get Agent Post 廣告-獲取首頁廣告
        [ActionName("getPost")]
        [HttpPost]
        [SystemMaintenanceFilter]
        public IHttpActionResult GetPost([FromBody] Models.V2.GetPostRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            string token = string.Empty;
            if (Request.Headers.Authorization != null) {
                token = Request.Headers.Authorization.Parameter;
            }
            var _rp = _dao.GetPost(pRt, token);
            return Ok(_rp);
        }
        #endregion

        #region 19.2 廣告-獲取啟動廣告
        //19.2 Get Agent Popup Post 廣告-獲取啟動廣告
        [ActionName("getPopupPost")]
        [HttpPost]
        [SystemMaintenanceFilter]
        public IHttpActionResult GetPopupPost([FromBody] Models.V2.GetPopupPostRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            string token = string.Empty;
            if (Request.Headers.Authorization != null) {
                token = Request.Headers.Authorization.Parameter;
            }
            var _rp = _dao.GetPopupPost(pRt, token);
            return Ok(_rp);
        }
        #endregion

        #region 19.3 廣告-獲取廣告詳情
        //19.3 Get Agent Post Detail 廣告-獲取廣告詳情
        [ActionName("getPostDetail")]
        [HttpPost]
        [SystemMaintenanceFilter]
        public IHttpActionResult GetPostDetail([FromBody] Models.V2.GetPostDetailRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            string token = string.Empty;
            if (Request.Headers.Authorization != null) {
                token = Request.Headers.Authorization.Parameter;
            }
            var _rp = _dao.GetPostDetail(pRt, token);
            return Ok(_rp);
        }
        #endregion

        #region 19.4 廣告-分享廣告
        //19.4 Share Agent Post 廣告-分享廣告
        [ActionName("sharePost")]
        [HttpPost]
        [SystemMaintenanceFilter]
        public IHttpActionResult SharePost([FromBody] Models.V2.SharePostRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            string token = string.Empty;
            if (Request.Headers.Authorization != null) {
                token = Request.Headers.Authorization.Parameter;
            }
            var _rp = _dao.SharePost(pRt, token);
            return Ok(_rp);
        }
        #endregion

        #region 19.5 廣告-讚好廣告
        //19.5 Like Agent Post 廣告-讚好廣告
        [ActionName("likePost")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult LikePost([FromBody] LikePostRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            string token = string.Empty;
            if (Request.Headers.Authorization != null) {
                token = Request.Headers.Authorization.Parameter;
            }
            var _rp = _dao.LikePost(pRt, token);
            return Ok(_rp);
        }
        #endregion

        #region 19.6 廣告-取消讚好廣告
        //19.6 Unlike Agent Post 廣告-取消讚好廣告
        [ActionName("unlikePost")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult UnlikePost([FromBody] LikePostRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            string token = string.Empty;
            if (Request.Headers.Authorization != null) {
                token = Request.Headers.Authorization.Parameter;
            }
            var _rp = _dao.UnlikePost(pRt, token);
            return Ok(_rp);
        }
        #endregion

        #region 20.1 客服-獲取用戶及助理列表
        //20.1 Agent Get Chat User List 客服-獲取用戶及助理列表
        [ActionName("agentGetChatUserList")]
        [HttpPost]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult AgentGetChatUserList([FromBody] AgentGetChatUserListRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            if (Request.Headers.Authorization != null) {
                pRt.pToken = Request.Headers.Authorization.Parameter;
            }
            var _rp = _dao.AgentGetChatUserList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 20.2 客服-獲取跟進用戶及助理列表
        //20.2 [Sunpeople] Agent Follow Get Chat User List 客服-獲取跟進用戶及助理列表
        [ActionName("agentFollowGetChatUserList")]
        [HttpPost]
        public IHttpActionResult AgentFollowGetChatUserList([FromBody] AgentFollowGetChatUserListRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.AgentFollowGetChatUserList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 20.3 客服-跟進人登入
        //20.3 [Sunpeople] Agent Follow Chat Login 客服-跟進人登入
        [ActionName("agentFollowChatLogin")]
        [HttpPost]
        public IHttpActionResult AgentFollowChatLogin([FromBody] AgentFollowChatLoginRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.AgentFollowChatLogin(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 20.4 客服-戶口登入
        //20.4 Agent Chat Login 客服-戶口登入
        [ActionName("agentChatLogin")]
        [HttpPost]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult AgentChatLogin([FromBody] AgentChatLoginRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            if (Request.Headers.Authorization != null) {
                pRt.pToken = Request.Headers.Authorization.Parameter;
            }
            var _rp = _dao.AgentChatLogin(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 20.5 客服-獲取用戶資料
        //20.5 [Sunpeople] Agent Follow Get Chat User Info 客服-獲取用戶資料
        [ActionName("agentFollowGetChatUserInfo")]
        [HttpPost]
        public IHttpActionResult AgentFollowGetChatUserInfo([FromBody] AgentFollowGetChatUserInfoRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.AgentFollowGetChatUserInfo(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 20.6 客服-獲取跟進人個人資料
        //20.6 [Sunpeople] Agent Follow Get Self Info 客服-獲取跟進人個人資料
        [ActionName("agentFollowGetSelfInfo")]
        [HttpPost]
        public IHttpActionResult AgentFollowGetSelfInfo([FromBody] AgentFollowGetSelfInfoRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.AgentFollowGetSelfInfo(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 20.7 客服-獲取代理戶口列表
        //20.7 [Sunpeople] Agent Follow Get User Agent List 客服-獲取代理戶口列表
        [ActionName("agentFollowGetUserAgentList")]
        [HttpPost]
        public IHttpActionResult AgentFollowGetUserAgentList([FromBody] AgentFollowGetChatUserInfoRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.AgentFollowGetUserAgentList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 20.8 客服-獲取隊伍跟進用戶列表
        //20.8 Agent Follow Get Chat User List 客服-獲取隊伍跟進用戶列表
        [ActionName("agentFollowGetTeamChatUserList")]
        [HttpPost]
        public IHttpActionResult AgentFollowGetTeamChatUserList([FromBody] AgentFollowGetTeamChatUserListRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.AgentFollowGetTeamChatUserList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 21.1 系統維護-獲取維護詳情
        //21.1 Get System Maintenance 系統維護-獲取維護詳情
        [ActionName("getSysMaintenance")]
        [HttpPost]
        public IHttpActionResult GetSystemMaintenance([FromBody] GetSystemMaintenanceRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetSystemMaintenance(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 21.2 系統維護-維護設定
        //Refer to FinanceInternalController
        #endregion

        #region 22.1 帳戶紀錄-獲取帳戶行動紀錄
        //22.1 Get Account Action History With Filter  帳戶紀錄-獲取帳戶行動紀錄
        [ActionName("getAccountActionHistWithFilter")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        [JwtAuthActionFilterV4]
        //[AppIdleFilter]
        //[AppTokenExtendFilter]
        public IHttpActionResult GetAccountActionHistWithFilter([FromBody] GetAccountActionHistWithFilterRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAccountActionHistWithFilter(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 23.2 最新條款
        //23.2 最新條款
        [ActionName("getLastFinAppTerms")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult GetLastFinAppTerms([FromBody] GetLastFinAppTermsRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetLastFinAppTerms(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 23.4 新增條款Log
        //23.4 新增條款Log
        [ActionName("setFinAppTermsLog")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult SetFinAppTermsLog([FromBody] SetFinAppTermsLogRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.SetFinAppTermsLog(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 24.1 Setting
        //24.1 Setting
        [ActionName("getSupremeSysSetting")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult GetSupremeSysSetting() {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetSupremeSysSetting();
            return Ok(_rp);
        }
        #endregion


        #region 25.1 Gift 會員訊息 - 禮遇記錄功能 
        //25.1 Gift List
        [ActionName("getAgentGiftList")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult GetAgentGiftList([FromBody] FinAppGetAgentGiftListRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentGiftList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 25.2 Gift Detail 會員訊息 - 禮遇記錄功能 詳細
        //25.2 Gift detail
        [ActionName("getAgentGiftByRowID")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult GetAgentGiftByRowID([FromBody] GetAgentGiftByRowIDRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentGiftByRowID(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 25.3 Agent Booking List 會員資訊 - 訂務記錄功能
        //25.3 Agent Booking List
        [ActionName("getAgentBookingList")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult GetAgentBookingList([FromBody] FinAppGetAgentBookingListRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentBookingList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 25.4 Get Agent Total Commission 戶口回贈顯示修改 - 總回增
        // 25.4 Get Agent Total Commission
        [ActionName("getAgentTotalCommission")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult GetAgentTotalCommission([FromBody] GetAgentTotalCommissionRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentTotalCommission(pRt);
            return Ok(_rp);
        }

        #endregion

        #region 25.5 Get Agent Commission Summary 戶口回贈顯示修改 - 概況
        // 25.5 Get Agent Commission Summary
        [ActionName("getAgentCommissionSummary")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult GetAgentCommissionSummary([FromBody] GetAgentCommissionSummaryRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentCommissionSummary(pRt);
            return Ok(_rp);
        }

        #endregion


        #region 25.6 Get Agent Commission Detail 戶口回贈顯示修改 - 詳細
        // 25.6 Get Agent Commission Detail
        [ActionName("getAgentCommissionDetail")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult GetAgentCommissionDetail([FromBody] GetAgentCommissionDetailRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentCommissionDetail(pRt);
            return Ok(_rp);
        }

        #endregion

        #region 25.7 需求申請
        //25.7 需求申請
        [ActionName("getRequestOrderList")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult GetRequestOrderList([FromBody] GetRequestOrderListRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetRequestOrderList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 26.1 Get Agent App Auth Permission 查詢戶口授權權限
        // 26.1 Get Agent Auth Permission 查詢戶口授權權限
        [ActionName("getAgentAppAuthPermission")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult GetAgentAppAuthPermission([FromBody] Supreme_GetAppAuthPermissionRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentAppAuthPermission(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 26.2 Set Agent App Auth Permission 更新戶口授權權限
        // 26.2 Set Agent App Auth Permission 更新戶口授權權限
        [ActionName("setAgentAppAuthPermission")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult SetAgentAppAuthPermission([FromBody] Supreme_SetProcessAgentAuthWithPermission_Rt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.SetAgentAppAuthPermission(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 26.3 Get Agent App Auth List 查詢戶口授權列表
        // 26.3 Get Agent App Auth List 查詢戶口授權列表
        [ActionName("GetAgentAppAuthList")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult GetAgentAppAuthList([FromBody] GetAgentAppAuthList_Rt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetAgentAppAuthList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 27.1 Set Share Article 分享廣告
        // 27.1 Set Share Article 分享廣告
        [ActionName("setShareArticle")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult SetShareArticle([FromBody] SetShareArticleRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.SetShareArticle(pRt);
            return Ok(_rp);
        }

        #endregion  



        #region 27.2 Set toggle like Article 讚好/不讚好廣告
        // 27.2 Set toggle like Article 讚好/不讚好廣告
        [ActionName("setToggleLikeArticle")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult SetToggleLikeArticle([FromBody] SetToggleLikeArticleRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.SetToggleLikeArticle(pRt);
            return Ok(_rp);
        }

        #endregion  


        #region 27.3 Get article list APP 廣告 LIST
        // 27.3 Get article list APP 廣告 LIST
        [ActionName("getArticleList")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult GetArticleList([FromBody] GetArticleListRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetArticleList(pRt);
            return Ok(_rp);
        }

        #endregion  

        #region 27.4 Get article by rowID APP 廣告 detail
        // 27.4 Get article by rowID APP 廣告 detail
        [ActionName("getArticleByRowID")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult GetArticleByRowID([FromBody] GetArticleByRowIDRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetArticleByRowID(pRt);
            return Ok(_rp);
        }

        #endregion  

        #region 27.5 Get article display by rowID APP 廣告 detail (no preview photo)
        // 27.5 Get article display by rowID APP 廣告 detail (no preview photo)
        [ActionName("getArticleDisplayByRowID")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult GetArticleDisplayByRowID([FromBody] GetArticleByRowIDRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetArticleDisplayByRowID(pRt);
            return Ok(_rp);
        }

        #endregion  


        #region 27.6 Get article doc file APP 廣告 媒體 
        // 27.6 Get article doc file APP 廣告 媒體 
        [ActionName("getArticleDocFile")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult GetArticleDocFile([FromBody] GetArticleDocFileRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetArticleDocFile(pRt);
            return Ok(_rp);
        }

        #endregion

        #region 28.1 Get Supreme Contact Us List 聯絡我們
        // 28.1 Get Supreme Contact Us List 聯絡我們
        [ActionName("getSupremeContactUsList")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult GetSupremeContactUsList([FromBody] GetSupremeContactUsListRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetSupremeContactUsList(pRt);
            return Ok(_rp);
        }

        #endregion

        #region 29.1 Get Limo Recent Check Point List  訂車 出發地/目的地 - 搜尋
        // 29.1 Get Limo Recent Check Point List  訂車 出發地/目的地 - 搜尋
        [ActionName("getLimoRecentCheckPointList")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult GetLimoRecentCheckPointList([FromBody] GetLimoRecentCheckPointListRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetLimoRecentCheckPointList(pRt);
            return Ok(_rp);
        }

        #endregion

        #region 29.2 Set Supreme Search History  訂車 出發地/目的地 - 搜尋記錄
        // 29.2 Set Supreme Search History  訂車 出發地/目的地 - 搜尋記錄
        [ActionName("setSupremeSearchHistory")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult SetSupremeSearchHistory([FromBody] SetSupremeSearchHistoryRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.SetSupremeSearchHistory(pRt);
            return Ok(_rp);
        }

        #endregion

        #region 29.3 Set Supreme Update Limo Status  訂車 更改limo order status
        // 29.3 Set Supreme Update Limo Status  訂車 更改limo order status
        [ActionName("setUpdateLimoStatus")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult SetUpdateLimoStatus([FromBody] SetUpdateLimoStatusRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.Supreme_SetUpdateLimoStatus(pRt);
            return Ok(_rp);
        }

        #endregion

        #region 29.4 Get Limo Check Point List  訂車 出發地/目的地 list
        // 29.4 Get Limo Check Point List  訂車 出發地/目的地 list
        [ActionName("getLimoCheckPointList")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult GetLimoCheckPointList([FromBody] GetLimoCheckPointListRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetLimoCheckPointList(pRt);
            return Ok(_rp);
        }

        #endregion

        #region 29.5 Clear Limo Redis  訂車 清redis
        // 29.5 Clear Limo Redis  訂車 清redis
        [ActionName("clearLimoPointRedis")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult ClearLimoPointRedis([FromBody] ClearLimoPointRedisRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.ClearLimoPointRedis(pRt);
            return Ok(_rp);
        }

        #endregion

        #region 29.6 Get Limo Order By RowID   訂車 訂車記錄 By RowID
        // 29.6 Get Limo Order By RowID   訂車 訂車記錄 By RowID
        [ActionName("getLimoOrder_ByRowID")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult GetLimoOrder_ByRowID([FromBody] GetLimoOrder_ByRowIDRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.GetLimoOrder_ByRowID(pRt);
            return Ok(_rp);
        }

        #endregion

        #region 29.7 Set Cancel Limo Order 取消訂車
        // 29.7 Set Cancel Limo Order 取消訂車
        [ActionName("setCancelLimoOrder")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult SetCancelLimoOrder([FromBody] SetCancelLimoOrderRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.SetCancelLimoOrder(pRt);
            return Ok(_rp);
        }

        #endregion

        #region 29.8 Set Process Limo Order 訂車
        // 29.7 Set Process Limo Order 訂車
        [ActionName("setProcessLimo")]
        [HttpPost]
        [SystemMaintenanceFilter]
        [DeviceHashActionFilter]
        public IHttpActionResult SetProcessLimo([FromBody] SetProcessLimoRt pRt) {
            DataAccessObjectV5 _dao = new DataAccessObjectV5();
            var _rp = _dao.SetProcessLimo(pRt);
            return Ok(_rp);
        }

        #endregion  


    }
}
