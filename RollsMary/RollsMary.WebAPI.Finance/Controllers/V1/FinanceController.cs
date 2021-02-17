using RollsMary.WebAPI.Finance.DataContext;
using RollsMary.WebAPI.Finance.Info;
using RollsMary.WebAPI.Finance.Models.Filter;
using RollsMary.WebAPI.Finance.Models.V1;
using System.Web.Http;

namespace RollsMary.WebAPI.Finance.Controllers.V1 {
    public class FinanceController : ApiController {

        [ActionName("get_version")]
        [HttpGet, HttpPost]
        public string GetVersion() {
            return "V1";
        }

        #region 1.1 獲取登錄電話的狀態
        //1.1 Get Login Tel Status
        [ActionName("getLoginTelStatus")]
        [HttpPost]
        public IHttpActionResult GetLoginTelStatus([FromBody] GetLoginTelStatusRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetLoginTelStatus(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.2 有密碼電話的登錄
        //1.2 Tel Login 有密碼電話的登錄
        [ActionName("telLogin")]
        [HttpPost]
        public IHttpActionResult TelLogin([FromBody] TelLoginRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.TelLogin(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.3 設置密碼
        //1.3 Set Agent Login Password 設置密碼
        [ActionName("setAgentLoginPassword")]
        [HttpPost]
        public IHttpActionResult SetAgentLoginPassword([FromBody] SetAgentLoginPasswordRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetAgentLoginPassword(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.4 電話忘記密碼
        //1.4 Set Tel Forgot Password 電話忘記密碼
        [ActionName("setTelForgotPassword")]
        [HttpPost]
        public IHttpActionResult SetTelForgotPassword([FromBody] SetTelForgotPasswordRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetTelForgotPassword(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.5 獲取登錄電話戶口列表
        //1.5 GetLoginTelAgentList 獲取登錄電話戶口列表
        [ActionName("getLoginTelAgentList")]
        [HttpPost]
        public IHttpActionResult GetLoginTelAgentList([FromBody] GetLoginTelAgentListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetLoginTelAgentList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.6 獲取戶口帳戶列表
        //1.6 GetAgentAccountList 獲取戶口帳戶列表
        [ActionName("getAgentAccList")]
        [HttpPost]
        public IHttpActionResult GetAgentAccList([FromBody] GetAgentAccListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentAccList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.7 查詢戶口電話連結狀態
        //1.7 Check Tel Binding Status  查詢戶口電話連結狀態
        [ActionName("checkTelBindingStatus")]
        [HttpPost]
        public IHttpActionResult CheckTelBindingStatus([FromBody] CheckTelBindingStatusRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.CheckTelBindingStatus(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.8 一次性密碼認證請求
        //1.8 Set RequestId 一次性密碼認證請求
        [ActionName("setRequestId")]
        [HttpPost]
        public IHttpActionResult SetRequestId([FromBody] SetRequestIdRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetRequestId(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.9 一次性密碼認證的確認
        //1.9 Set Verify All Pass 一次性密碼認證的確認
        [ActionName("setVerifyAllPass")]
        [HttpPost]
        public IHttpActionResult SetVerifyAllPass([FromBody] SetVerifyAllPassRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetVerifyAllPass(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.10 跳過一次性密碼認證的確認
        //1.10 Set Skip Verify All Pass 跳過一次性密碼認證的確認
        [ActionName("setSkipVerifyAllPass")]
        [HttpPost]
        public IHttpActionResult SetSkipVerifyAllPass([FromBody] SetVerifyAllPassRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetSkipVerifyAllPass(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.11 重設一次性密碼
        //1.11 Reset One Time Password 重設一次性密碼
        [ActionName("resetOneTimePassword")]
        [HttpPost]
        public IHttpActionResult ResetOneTimePassword([FromBody] ResetOneTimePasswordRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.ResetOneTimePassword(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.12 核對槍手行動碼
        //1.12 Get User Info By Action Code 核對槍手行動碼
        [ActionName("getUserInfoByActionCode")]
        [HttpPost]
        public IHttpActionResult GetUserInfoByActionCode([FromBody] GetUserInfoByActionCodeRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetUserInfoByActionCode(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.13 獲取驗證碼
        //1.13 Get Captcha 獲取驗證碼
        [ActionName("getCaptcha")]
        [HttpPost]
        public IHttpActionResult GetCaptcha([FromBody] GetCaptchaRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetCaptcha(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.14 獲取戶口帳戶 (按搜索字符串)
        //1.14 Get Agent By Search Str 獲取戶口帳戶 (按搜索字符串)
        [ActionName("getAgentBySearchStr")]
        [HttpPost]
        public IHttpActionResult GetAgentBySearchStr([FromBody] GetAgentBySearchStrRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentBySearchStr(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.15 Login flow get JWT token and user permission
        //1.15 登入Token 及 權限
        [ActionName("agentTelLogin")]
        [HttpPost]
        public IHttpActionResult AgentTelLogin([FromBody] AgentTelLoginRt pRt) {
            string token = string.Empty;
            if (Request.Headers.Authorization != null) {
                token = Request.Headers.Authorization.Parameter;
            } else {
                token = pRt.pToken;
            }
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.AgentTelLogin(pRt, token);
            return Ok(_rp);
        }
        #endregion

        #region 1.16 獲取場館列表
        //1.16 Get Company List 獲取場館列表
        [ActionName("getCompanyList")]
        [HttpPost]
        public IHttpActionResult GetCompanyList([FromBody] GetCompanyListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetCompanyList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.17 設置戶口配置權限 [APPS管理選單]
        //1.17 Set Agent Config Permission 設置戶口配置權限 [APPS管理選單]
        [ActionName("setAgentConfigPermission")]
        [HttpPost]
        public IHttpActionResult SetAgentConfigPermission([FromBody] SetAgentConfigPermissionRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetAgentConfigPermission(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.18 獲取戶口帳戶資料 (按搜索戶口)
        //1.18 Get Agent Info By AgentCodeIn 獲取戶口帳戶資料 (按搜索戶口)
        [ActionName("getAgentInfoByAgentCodeIn")]
        [HttpPost]
        public IHttpActionResult GetAgentInfoByAgentCodeIn([FromBody] GetAgentInfoByAgentCodeInRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentInfoByAgentCodeIn(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.19 設置戶口接受Apps協議
        //1.19 Set Accept The App Agreement 設置戶口接受Apps協議
        [ActionName("setAcceptAppAgreement")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult SetAcceptAppAgreement([FromBody] SetAcceptAppAgreementRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetAcceptAppAgreement(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.20 獲取最新登錄的最新資料
        //1.20 Get Latest Login Info  獲取最新登錄的最新資料
        [ActionName("getLatestLoginInfo")]
        [HttpPost]
        public IHttpActionResult GetLatestLoginInfo([FromBody] GetLatestLoginInfoRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetLatestLoginInfo(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.21 二維碼一次性登錄
        //1.21 One Time Login By QRCode 二維碼一次性登錄
        [ActionName("qrCodeOneTimeLogin")]
        [HttpPost]
        public IHttpActionResult QRCodeOneTimeLogin([FromBody] QRCodeOneTimeLoginRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.QRCodeOneTimeLogin(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.22 二維碼激活戶口
        //1.22 Agent Active Account By QRCode 二維碼激活戶口
        [ActionName("agentActiveAccountByQRCode")]
        [HttpPost]
        public IHttpActionResult AgentActiveAccountByQRCode([FromBody] AgentActiveAccountByQRCodeRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.AgentActiveAccountByQRCode(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 1.23 登出電話戶口及取消JWT Token
        //1.23 Logout and expire current JWT Token 登出電話戶口及取消JWT Token
        [ActionName("logoutAndExpireCurrentJWTToken")]
        [HttpPost]
        public IHttpActionResult LogoutAndExpireCurrentJWTToken([FromBody] LogoutAndExpireCurrentJWTTokenRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.LogoutAndExpireCurrentJWTToken(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 2.1 戶口概況 [折算成HKD]
        //2.1 Get Agent Summary In HKD 戶口概況 [折算成HKD]
        [ActionName("getAgentSummaryInHKD")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetAgentSummaryInHKD([FromBody] GetAgentSummaryInHKDRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentSummaryInHKD(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 2.2 戶口概況-戶口總貸款 [折算成HKD]
        //2.2 Get Agent Marker In HKD  戶口概況-戶口總貸款 [折算成HKD]
        [ActionName("getAgentMarkerInHKD")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetAgentMarkerInHKD([FromBody] GetAgentMarkerInHKDRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentMarkerInHKD(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 2.3 戶口概況-戶口轉碼/戶口上下數
        //2.3 Get Agent Summary List 戶口概況-戶口轉碼/戶口上下數
        [ActionName("getAgentSummaryList")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetAgentSummaryList([FromBody] GetAgentSummaryListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentSummaryList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 2.4 戶口概況(概覽) [折算成HKD]
        //2.4 Get Agent Summary Total in HKD 戶口概況(概覽) [折算成HKD]
        [ActionName("getAgentSummaryTotalInHKD")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetAgentSummaryTotalInHKD([FromBody] GetAgentSummaryTotalInHKDRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentSummaryTotalInHKD(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 2.5 戶口概況-戶口轉碼/戶口上下數(詳情)
        //2.5 Get Agent Summary Detail 戶口概況-戶口轉碼/戶口上下數(詳情)
        [ActionName("getAgentSummaryDetail")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetAgentSummaryDetail([FromBody] GetAgentSummaryDetailRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentSummaryDetail(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 2.6 戶口概況-獲取戶口(會員卡)二維碼
        //2.6 Get Agent QR Code 戶口概況-獲取戶口(會員卡)二維碼
        [ActionName("getAgentQRCode")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetAgentQRCode([FromBody] GetAgentQRCodeRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentQRCode(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 2.7 戶口概況-戶口消費明細
        //2.7 Get Agent Expense Detail 戶口概況-戶口消費明細
        [ActionName("getAgentExpenseDetail")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetAgentExpenseDetail([FromBody] GetAgentExpenseDetailRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentExpenseDetail(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 2.8 戶口概況-戶口積分/消費概況
        //2.8 Get Agent Point 戶口概況-戶口積分/消費概況
        [ActionName("getAgentPoint")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetAgentPoint([FromBody] GetAgentPointRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentPoint(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 2.9 戶口概況-戶口(本月)積分明細
        //2.9 Get Agent Current Month Detail Summary 戶口概況-戶口(本月)積分明細
        [ActionName("getAgentPointDtlByMth")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetAgentPointDtlByMth([FromBody] GetAgentPointDtlByMthRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentPointDtlByMth(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 2.10 戶口概況-戶口(累計)積分狀況明細
        //2.10 Get Agent B/F Point Detail Summary  戶口概況-戶口(累計)積分狀況明細
        [ActionName("getAgentBFPointSummary")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetAgentBFPointSummary([FromBody] GetAgentBFPointSummaryRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentBFPointSummary(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 2.11 戶口概況-戶口欠前消費明細 
        //2.11 Get Agent B/F Expense Detail Summary  戶口概況-戶口欠前消費明細 
        [ActionName("getAgentBFExpenseSummary")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetAgentBFExpenseSummary([FromBody] GetAgentBFExpenseSummaryRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentBFExpenseSummary(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 3.1 戶口貸款
        //3.1 Get Agent Marker Summary  戶口貸款
        [ActionName("getAgentMarkerSummary")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetAgentMarkerSummary([FromBody] GetAgentMarkerSummaryRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentMarkerSummary(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 3.2 戶口貸款-貸款/過期貸款明細
        //3.2 Get Agent Marker Detail by Type  戶口貸款-貸款/過期貸款明細
        [ActionName("getAgentMarkerDetailByType")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetAgentMarkerDetailByType([FromBody] GetAgentMarkerDetailByTypeRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentMarkerDetailByType(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 3.3 戶口貸款-凍結貸款明細
        //3.3 Get Freeze Marker Detail  戶口貸款-凍結貸款明細
        [ActionName("getFreezeMarkerDtl")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetFreezeMarkerDtl([FromBody] GetFreezeMarkerDtlRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetFreezeMarkerDtl(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 3.4 戶口貸款-罰息明細
        //3.4 Get Agent Penalty Detail  戶口貸款-罰息明細
        [ActionName("getPenaltyDetail")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetPenaltyDetail([FromBody] GetPenaltyDetailRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetPenaltyDetail(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 4.1 下線管理-下線貸款
        //4.1 Get Sub Agent Marker 下線管理-下線貸款
        [ActionName("getSubAgentMarkerDetail")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetSubAgentMarkerDetail([FromBody] GetSubAgentMarkerDetailRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetSubAgentMarkerDetail(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 4.2 下線管理-下線轉碼
        //4.2 Get Sub Agent Rolling 下線管理-下線轉碼
        [ActionName("getSubAgentRollingDetail")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetSubAgentRollingDetail([FromBody] GetSubAgentRollingDetailRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetSubAgentRollingDetail(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 4.3 下線管理-下線收益/共通積分/永利積分
        //4.3 Get Sub Agent Commission 下線管理-下線收益/共通積分/永利積分
        [ActionName("getSubAgentCommission")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetSubAgentCommission([FromBody] GetSubAgentCommissionRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetSubAgentCommission(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 4.4 下線管理-管理列表 [依類型]
        //4.4 Get Sub Agent Latest List 下線管理-下線管理列表 [依類型]
        [ActionName("getSubAgentLatestList")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetSubAgentLatestList([FromBody] GetSubAgentLatestListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetSubAgentLatestList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 4.5 下線管理-下線戶口資料
        //4.5 Get Sub Agent Info 下線管理-下線戶口資料
        [ActionName("getSubAgentInfo")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetSubAgentInfo([FromBody] GetSubAgentInfoRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetSubAgentInfo(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 4.6 下線管理-下線戶口資料-批額資料
        //4.6 Get Sub Agent Credit 下線管理-下線戶口資料-批額資料
        [ActionName("getSubAgentCredit")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetSubAgentCredit([FromBody] GetSubAgentCreditRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetSubAgentCredit(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 4.7 下線管理–下線戶口資料–最近3個月轉碼
        //4.7 Get Sub Agent Rolling By Months 下線管理–下線戶口資料–最近3個月轉碼
        [ActionName("getSubAgentRollingByMonths")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetSubAgentRollingByMonths([FromBody] GetSubAgentRollingByMonthsRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetSubAgentRollingByMonths(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 4.8 下線管理-下線列表
        //4.8 Get Sub Agent Level Info 下線管理-下線列表
        [ActionName("getSubAgentLevelInfo")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetSubAgentLevelInfo([FromBody] GetSubAgentLevelInfoRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetSubAgentLevelInfo(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 4.9 下線管理-下線收益(詳情)
        //4.9 Get Sub Agent Comm Detail 下線管理-下線收益(詳情)
        [ActionName("getSubAgentCommDetail")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetSubAgentCommDetail([FromBody] GetSubAgentCommDetailRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetSubAgentCommDetail(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 4.10 下線管理-總批額
        //4.10 Get Sub Agent Credit Total 下線管理-總批額
        [ActionName("getSubAgentCreditTotal")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetSubAgentCreditTotal([FromBody] GetSubAgentCreditTotalRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetSubAgentCreditTotal(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 4.11 下線管理-下線最新記錄
        //4.11 Get Sub Agent Latest Records 下線管理-下線最新記錄
        [ActionName("getSubAgentLatestRecords")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetSubAgentLatstRecords([FromBody] GetSubAgentLatestRecordsRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetSubAgentLatestRecords(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 4.12 下線管理-下線貸款/下線轉碼/下線收益(詳情)
        //4.12 Get Sub Agent Info Dtl By Type 下線管理-下線貸款/下線轉碼/下線收益(詳情)
        [ActionName("getSubAgentInfoDtlByType")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetSubAgentInfoDtlByType([FromBody] GetSubAgentInfoDtlByTypeRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetSubAgentInfoDtlByType(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 4.13 下線管理-下線貸款/下線轉碼/下線收益(總數)
        //4.13 Get Sub Agent Info By Type 下線管理-下線貸款/下線轉碼/下線收益(總數)
        [ActionName("getSubAgentInfoByType")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetSubAgentInfoByType([FromBody] GetSubAgentInfoByTypeRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetSubAgentInfoByType(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 4.14 下線管理-概覽
        //4.14 Get Sub Agent Summary 下線管理-概覽
        [ActionName("getSubAgentSummary")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetSubAgentSummary([FromBody] GetSubAgentSummaryRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetSubAgentSummary(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 5.1 戶口股本
        //5.1 Get Agent Capital 戶口股本
        [ActionName("getAgentCapital")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetAgentCapital([FromBody] GetAgentCapitalRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentCapital(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 6.1 報表-借貸現況表
        //6.1 Get Marker Report  報表-借貸現況表
        [ActionName("getReportMarker")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetReportMarker([FromBody] GetReportMarkerRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetReportMarker(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 6.2 報表-借貸提存表
        //6.2 Get Marker Tran Report  報表-借貸提存表
        [ActionName("getReportMarkerTran")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetReportMarkerTran([FromBody] GetReportMarkerTranRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetReportMarkerTran(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 6.3 報表-存碼細數表
        //6.3 Get Store Report  報表-存碼細數表
        [ActionName("getReportStore")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetReportStore([FromBody] GetReportStoreRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetReportStore(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 6.4 報表-轉碼總數表
        //6.4 Get Rolling Summary Report  報表-轉碼總數表
        [ActionName("getReportRollingSummary")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetReportRollingSummary([FromBody] GetReportRollingSummaryRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetReportRollingSummary(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 6.5 報表-轉碼細數表
        //6.5 Get Rolling Detail Report  報表-轉碼細數表
        [ActionName("getReportRollingDetail")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetReportRollingDetail([FromBody] GetReportRollingDetailRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetReportRollingDetail(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 6.6 報表-消費報表
        //6.6 Get Expenses Report  報表-消費報表
        [ActionName("getReportExpense")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetReportExpense([FromBody] GetReportExpenseRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetReportExpense(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 6.7 報表-出糧報表
        //6.7 Get Commission Report   報表-出糧報表
        [ActionName("getReportCommission")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetReportCommission([FromBody] GetReportCommissionRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetReportCommission(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 6.8 報表-借貸現況表(海外)
        ////6.8 Get Marker Report (Foreign)  報表-借貸現況表(海外)
        //[ActionName("getReportMarkerForeign")]
        //[HttpPost]
        //[JwtAuthActionFilter]
        //public IHttpActionResult GetReportMarkerForeign([FromBody] GetReportMarkerSpecialRt pRt) {
        //    DataAccessObject _dao = new DataAccessObject();
        //    var _rp = _dao.GetReportMarkerForeign(pRt);
        //    return Ok(_rp);
        //}
        #endregion

        #region 6.9 報表-借貸現況表(營運)
        ////6.9 Get Marker Report (Operate)  報表-借貸現況表(營運)
        //[ActionName("getReportMarkerOperate")]
        //[HttpPost]
        //[JwtAuthActionFilter]
        //public IHttpActionResult GetReportMarkerOperate([FromBody] GetReportMarkerSpecialRt pRt) {
        //    DataAccessObject _dao = new DataAccessObject();
        //    var _rp = _dao.GetReportMarkerOperate(pRt);
        //    return Ok(_rp);
        //}
        #endregion

        #region 7.1 戶口存款
        //7.1 Get Agent Bal 戶口存款
        [ActionName("getAgentBal")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetAgentBal([FromBody] GetAgentBalRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentBal(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 7.2 戶口存款-存款結餘
        //7.2 Get Agent Chip Tran Detail 戶口存款-存款結餘
        [ActionName("getAgentChipTranDetail")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetAgentChipTranDetail([FromBody] GetAgentChipTranDetailRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentChipTranDetail(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 8.1 轉賬-戶口存卡結餘
        //8.1 Get Agent StoreCashChip 轉賬-戶口存卡結餘
        [ActionName("getAgentStoreCashChip")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetAgentStoreCashChip([FromBody] GetAgentStoreCashChipRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentStoreCashChip(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 8.2 轉帳-我的好友
        //8.2 Get Agent Friend Lst 轉帳-我的好友
        [ActionName("getAgentFriendLst")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetAgentFriendLst([FromBody] GetAgentFriendLstRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentFriendLst(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 8.3 轉帳-新增好友
        //8.3 Set Agent Friend Lst 轉帳-新增好友
        [ActionName("setAgentFriendLst")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult SetAgentFriendLst([FromBody] SetAgentFriendLstRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetAgentFriendLst(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 8.4 轉帳-刪除好友
        //8.4 Remove Agent Friend Lst 轉帳-刪除好友
        [ActionName("removeAgentFriendLst")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult RemoveAgentFriendLst([FromBody] RemoveAgentFriendLstRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.RemoveAgentFriendLst(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 8.5 轉帳-戶口歷史
        //8.5 Get Transfer Centre Account History 轉帳-戶口歷史
        [ActionName("getTransferCentreAccHistory")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetTransferCentreAccHistory([FromBody] GetTransferCentreAccHistoryRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetTransferCentreAccHistory(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 8.6 轉帳-獲取戶口帳戶列表 (連好友關係)
        //8.6 Get Agent Account with friends relationship List 轉帳-獲取戶口帳戶列表 (連好友關係)
        [ActionName("getAgentAccWithFrdRelList")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetAgentAccWithFrdRelList([FromBody] GetAgentAccWithFrdRelListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentAccWithFrdRelList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 8.7 轉帳-刪除戶口歷史
        //8.7 Set Cancel Transfer Centre Account History 轉帳-刪除戶口歷史
        [ActionName("setCancelTransferCentreAccHistory")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult SetCancelTransferCentreAccHistory([FromBody] SetCancelTransferCentreAccHistoryRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetCancelTransferCentreAccHistory(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 8.8 轉賬-戶口地區存卡結餘
        //8.8 Get Agent Store Cash Chip By Location 轉賬-戶口地區存卡結餘
        [ActionName("getAgentStoreCashChipByLocation")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetAgentStoreCashChipByLocation([FromBody] GetAgentStoreCashChipByLocationRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentStoreCashChipByLocation(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 9.1 戶口動態
        //9.1 Get Agent In House Summary  戶口動態
        [ActionName("getAgentInHouseSummary")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetAgentInHouseSummary([FromBody] GetAgentInHouseSummaryRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentInHouseSummary(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 9.2 戶口動態-貴賓廳
        //9.2 Get Agent In House Summary By Cage  戶口動態-貴賓廳
        [ActionName("getAgentInHouseSummaryByCage")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetAgentInHouseSummaryByCage([FromBody] GetAgentInHouseSummaryByCageRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentInHouseSummaryByCage(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 10.1 訊息功能-訊息組別及項目
        //10.1 Get SMS Group Options List 訊息功能-訊息組別及項目
        [ActionName("getSMSGroupOptionsList")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetSMSGroupOptionsList([FromBody] GetSMSGroupOptionsListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetSMSGroupOptionsList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 10.2 訊息功能-訊息列表 (可過濾內容)
        //10.2 Get Agent SMS By Tel With Filter 訊息功能-訊息列表 (可過濾內容)
        [ActionName("getAgentSMSByTelWithFilter")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetAgentSMSByTelWithFilter([FromBody] GetAgentSMSByTelWithFilterRt pRt) {
            Finance_GetAgentInfoByJwtTokenResult _agentInfo = (Finance_GetAgentInfoByJwtTokenResult)Request.Properties["agentInfo"];
            if (_agentInfo != null) {
                pRt.pAgentCodeIn = _agentInfo.AgentCodeIn;
                pRt.pDialCode = _agentInfo.DialCode;
                pRt.pTel = _agentInfo.Tel;
            }

            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentSMSByTelWithFilter(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 10.3 訊息功能-訊息詳情 (可過濾內容)
        //10.3 Get Agent SMS By CompNo With Filter 訊息功能-訊息詳情  (可過濾內容)
        [ActionName("getAgentSMSByCompNoWithFilter")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetAgentSMSByCompNoWithFilter([FromBody] GetAgentSMSByCompNoWithFilterRt pRt) {
            Finance_GetAgentInfoByJwtTokenResult _agentInfo = (Finance_GetAgentInfoByJwtTokenResult)Request.Properties["agentInfo"];
            if (_agentInfo != null) {
                pRt.pAgentCodeIn = _agentInfo.AgentCodeIn;
                pRt.pDialCode = _agentInfo.DialCode;
                pRt.pTel = _agentInfo.Tel;
            }

            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentSMSByCompNoWithFilter(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 10.4 訊息功能-設置已讀訊息
        //10.4 Set SMS Read By MessageId 訊息功能-設置已讀訊息
        [ActionName("setSMSReadByMessageId")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult SetSMSReadByMessageId([FromBody] SetSMSReadByMessageIdRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetSMSReadByMessageId(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 10.5 訊息功能-獲取未讀訊息總數
        //10.5 Get SMS Total Unread By Tel 訊息功能-獲取未讀訊息總數
        [ActionName("getSMSTotUnreadByTel")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetSMSTotUnreadByTel([FromBody] GetSMSTotUnreadByTelRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetSMSTotUnreadByTel(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 10.6 訊息功能-訊息內容 
        //10.6 Get Agent SMS By MessageId  訊息功能-訊息內容 
        [ActionName("getAgentSMSByMessageId")]
        [HttpPost]
        public IHttpActionResult GetAgentSMSByMessageId([FromBody] GetAgentSMSByMessageIdRt pRt) {
            //Finance_GetAgentInfoByJwtTokenResult _agentInfo = (Finance_GetAgentInfoByJwtTokenResult)Request.Properties["agentInfo"];
            //if (_agentInfo != null) {
            //    pRt.pAgentCodeIn = _agentInfo.AgentCodeIn;
            //    pRt.pDialCode = _agentInfo.DialCode;
            //    pRt.pTel = _agentInfo.Tel;
            //}

            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentSMSByMessageId(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 10.7 訊息功能-全部訊息詳情
        //10.7 Get All SMS By CompNo 訊息功能-全部訊息詳情
        [ActionName("GetAllSMSByCompNo")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetAllSMSByCompNo([FromBody] GetAllSMSByCompNoRt pRt) {
            Finance_GetAgentInfoByJwtTokenResult _agentInfo = (Finance_GetAgentInfoByJwtTokenResult)Request.Properties["agentInfo"];
            if (_agentInfo != null) {
                pRt.pAgentCodeIn = _agentInfo.AgentCodeIn;
                pRt.pDialCode = _agentInfo.DialCode;
                pRt.pTel = _agentInfo.Tel;
            }

            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAllSMSByCompNo(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 10.8 訊息功能-全部訊息詳情 (最新十條和未讀加上下五條)

        //10.8 Get Latest And Unread SMS 訊息功能-全部訊息詳情 (最新十條和未讀加上下五條)
        [ActionName("GetLatestAndUnreadSMS")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetLatestAndUnreadSMS([FromBody] GetLatestAndUnreadSMSRt pRt) {
            Finance_GetAgentInfoByJwtTokenResult _agentInfo = (Finance_GetAgentInfoByJwtTokenResult)Request.Properties["agentInfo"];
            if (_agentInfo != null) {
                pRt.pAgentCodeIn = _agentInfo.AgentCodeIn;
                pRt.pDialCode = _agentInfo.DialCode;
                pRt.pTel = _agentInfo.Tel;
            }

            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetLatestAndUnreadSMS(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 10.9 訊息功能-設置已讀訊息 (按場館)
        //10.9 Set SMS As Read By CompNo 訊息功能-設置已讀訊息 (按場館)
        [ActionName("setSMSReadByCompNo")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult SetSMSReadByCompNo([FromBody] SetSMSReadByCompNoRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetSMSReadByCompNo(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 11.1 帳戶紀錄-獲取帳戶行動紀錄
        //11.1 Get Account Action History With Filter  帳戶紀錄-獲取帳戶行動紀錄
        [ActionName("getAccountActionHistWithFilter")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetAccountActionHistWithFilter([FromBody] GetAccountActionHistWithFilterRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAccountActionHistWithFilter(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 12.1 授權人-獲取授權人列表
        //12.1 Get Agent Auth List  授權人-獲取授權人列表
        [ActionName("getAgentAuthList")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetAgentAuthList([FromBody] GetAgentAuthListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentAuthList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 12.2 授權人-獲取授權人電話狀態列表
        //12.2 Get Agent Auth Tel Status List  授權人-獲取授權人電話狀態列表
        [ActionName("getAgentAuthTelStatusList")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetAgentAuthTelStatusList([FromBody] GetAgentAuthTelStatusListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentAuthTelStatusList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 12.3 授權人-獲取授權人配置權限[APPS管理選單]
        //12.3 Get Agent Auth Config Permission 授權人-獲取授權人配置權限[APPS管理選單]
        [ActionName("getAgentAuthConfigPermission")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetAgentAuthConfigPermission([FromBody] GetAgentAuthConfigPermissionRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentAuthConfigPermission(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 12.4 授權人-設置接受Apps授權人權限協議
        //12.4 Set Accept App Auth Perm Agreement 授權人-設置接受Apps授權人權限協議
        [ActionName("setAcceptAppAuthPermAgreement")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult SetAcceptAppAuthPermAgreement([FromBody] SetAcceptAppAuthPermAgreementRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetAcceptAppAuthPermAgreement(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 12.5 授權人-獲取Apps授權人權限協議設置
        //12.5 Get Accept App Auth Perm Agreement 授權人-獲取Apps授權人權限協議設置
        [ActionName("getAppAuthPermAgreementSetting")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetAppAuthPermAgreementSetting([FromBody] GetAppAuthPermAgreementSettingRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAppAuthPermAgreementSetting(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 13.1 戶口交易-設置戶口交易服務
        //13.1 Set Live Pit Request  戶口交易-設置戶口交易服務
        [ActionName("setLivePitRequest")]
        [HttpPost]
        public IHttpActionResult SetLivePitRequest([FromBody] SetLivePitRequestRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetLivePitRequest(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 13.2 戶口交易-取消戶口交易服務
        //13.2 Cancel Live Pit Request  戶口交易-取消戶口交易服務
        [ActionName("cancelLivePitRequest")]
        [HttpPost]
        public IHttpActionResult CancelLivePitRequest([FromBody] CancelLivePitRequestRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.CancelLivePitRequest(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 13.3 戶口交易-獲取戶口交易服務列表
        //13.3 Get Live Pit Request List  戶口交易-獲取戶口交易服務列表
        [ActionName("getLivePitRequestList")]
        [HttpPost]
        public IHttpActionResult GetLivePitRequestList([FromBody] GetLivePitRequestListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetLivePitRequestList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 13.4 戶口交易-獲取戶口交易服務詳情
        //13.4 Get Live Pit Request Detail  戶口交易-獲取戶口交易服務詳情
        [ActionName("getLivePitRequestDtl")]
        [HttpPost]
        public IHttpActionResult GetLivePitRequestDtl([FromBody] GetLivePitRequestDtlRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetLivePitRequestDtl(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 13.5 戶口交易-獲取戶口預約服務列表
        //13.5 Get Appointment Pit Request Service List 戶口交易-獲取戶口預約服務列表
        [ActionName("getAppointmentPitRequestList")]
        [HttpPost]
        public IHttpActionResult GetAppointmentPitRequestList([FromBody] GetAppointmentPitRequestListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAppointmentPitRequestList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 13.6 戶口交易-獲取戶口預約服務詳情
        //13.6 Get Appointment Pit Request Detail 戶口交易-獲取戶口預約服務詳情
        [ActionName("getAppointmentPitRequestDtl")]
        [HttpPost]
        public IHttpActionResult GetAppointmentPitRequestDtl([FromBody] GetAppointmentPitRequestDtlRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAppointmentPitRequestDtl(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 13.7 戶口交易-取消戶口預約服務
        //13.7 Set Cancel Appointment Pit Request  戶口交易-取消戶口預約服務
        [ActionName("setCancelAppointmentPitRequest")]
        [HttpPost]
        public IHttpActionResult SetCancelAppointmentPitRequest([FromBody] SetCancelAppointmentPitRequestRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetCancelAppointmentPitRequest(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 13.8 戶口交易-獲取生效中戶口預約服務列表
        //13.8 Get Active Appointment Pit Request Service List 戶口交易-獲取生效中戶口預約服務列表
        [ActionName("getActiveAppointmentPitRequestList")]
        [HttpPost]
        public IHttpActionResult GetActiveAppointmentPitRequestList([FromBody] GetActiveAppointmentPitRequestListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetActiveAppointmentPitRequestList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 14.1 實時包房-獲取貴賓廳賭枱列表
        //14.1 Get Table Tran List 實時包房-獲取貴賓廳賭枱列表
        [ActionName("getTableTranList")]
        [HttpPost]
        public IHttpActionResult GetTableTranList([FromBody] GetTableTranListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetTableTranList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 14.2 實時包房-獲取貴賓廳列表
        //14.2 Get Table Summary 實時包房-獲取貴賓廳列表
        [ActionName("getTableSummary")]
        [HttpPost]
        public IHttpActionResult GetTableSummary([FromBody] GetTableSummaryRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetTableSummary(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 14.3 實時包房-獲取貴賓廳列表/貴賓廳賭枱列表 圖
        //14.3 Get Table Image By Key 實時包房-獲取貴賓廳列表/貴賓廳賭枱列表 圖
        [ActionName("GetImageByKey")]
        [HttpPost]
        public IHttpActionResult GetImageByKey([FromBody] GetImageByKeyRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetImageByKey(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.1 [BO] 獲取戶口的電話列表
        //15.1 Get Agent Tel List [BO] 獲取戶口的電話列表
        [ActionName("getAgentTelList")]
        [HttpPost]
        public IHttpActionResult GetAgentTelList([FromBody] GetAgentTelListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentTelList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.2 [BO] 新增或修改戶口電話綁定手機
        //15.2 Set Agent Tel [BO] 新增或修改戶口電話綁定手機
        [ActionName("setAgentTel")]
        [HttpPost]
        public IHttpActionResult SetAgentTel([FromBody] SetAgentTelRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetAgentTel(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.3 設置戶口登錄需要兩步驗證 
        //15.3 Set Login Need Special OTP 設置戶口登錄需要兩步驗證
        [ActionName("setLoginNeedSpecialOTP")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult SetLoginNeedSpecialOTP([FromBody] SetLoginNeedSpecialOTPRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetLoginNeedSpecialOTP(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.4 獲取戶口登錄兩步驗證設置
        //15.4 Get Login Need Special OTP Setting  獲取戶口登錄兩步驗證設置
        [ActionName("getLoginNeedSpecialOTPSettings")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetLoginNeedSpecialOTPSettings([FromBody] GetLoginNeedSpecialOTPSettingsRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetLoginNeedSpecialOTPSettings(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.5 [BO] 獲取戶口搜索結果
        /// 15.5 Get Agent Search [BO] 獲取戶口搜索結果
        [ActionName("getAgentSearch")]
        [HttpPost]
        public IHttpActionResult GetAgentSearch([FromBody] GetAgentSearchRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentSearch(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.6 [BO] 獲取電話區號列表
        /// 15.6 Get DialCode List [BO] 獲取電話區號列表
        [ActionName("getDialCodeList")]
        [HttpPost]
        public IHttpActionResult GetDialCodeList([FromBody] GetDialCodeListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetDialCodeList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.7 [BO] 停用/啟用戶口電話號碼
        ///15.7 Set Agent Tel SysStatus [BO] 停用/啟用戶口電話號碼
        [ActionName("setAgentTelSysStatus")]
        [HttpPost]
        public IHttpActionResult SetAgentTelSysStatus([FromBody] SetAgentTelSysStatusRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetAgentTelSysStatus(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.8 [BO] 登出戶口電話號碼
        /// 15.8 Logout Agent Tel [BO] 登出戶口電話號碼
        [ActionName("logoutAgentTel")]
        [HttpPost]
        public IHttpActionResult LogoutAgentTel([FromBody] LogoutAgentTelRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.LogoutAgentTel(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.9 [BO] 獲取戶口的電話登入設備列表
        /// 15.9 Get Agent Tel Login Device List [BO] 獲取戶口的電話登入設備列表
        [ActionName("getAgentTelLoginDeviceList")]
        [HttpPost]
        public IHttpActionResult GetAgentTelLoginDeviceList([FromBody] GetAgentTelLoginDeviceListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentTelLoginDeviceList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.10 [BO] 獲取戶口的電話詳情
        /// 15.10 Get Agent Tel Detail [BO] 獲取戶口的電話詳情
        [ActionName("getAgentTelDetail")]
        [HttpPost]
        public IHttpActionResult GetAgentTelDetail([FromBody] GetAgentTelDetailRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentTelDetail(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.11 [BO] 設置戶口登錄需要兩步驗證 
        //15.11 Set Login Need Special OTP [BO] 設置戶口登錄需要兩步驗證
        [ActionName("boSetLoginNeedSpecialOTP")]
        [HttpPost]
        public IHttpActionResult BoSetLoginNeedSpecialOTP([FromBody] SetLoginNeedSpecialOTPRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.BoSetLoginNeedSpecialOTP(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.12 [BO] 獲取戶口查數易賬戶記錄 
        //15.12 Get Account Info Setting [BO] 獲取戶口查數易賬戶記錄
        [ActionName("getAccountInfoSetting")]
        [HttpPost]
        public IHttpActionResult GetAccountInfoSetting([FromBody] GetAccountInfoSettingRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAccountInfoSetting(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.13 [BO] 設置戶口查數易賬戶記錄 
        //15.13 Set Account Info Setting [BO] 設置戶口查數易賬戶記錄
        [ActionName("setAccountInfoSetting")]
        [HttpPost]
        public IHttpActionResult SetAccountInfoSetting([FromBody] SetAccountInfoSettingRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetAccountInfoSetting(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.14 [BO]  獲取戶口電話鎖定狀態
        //15.14 Get Agent Tel Lock Status [BO]  獲取戶口電話鎖定狀態
        [ActionName("getAgentTelLockStatus")]
        [HttpPost]
        public IHttpActionResult GetAgentTelLockStatus([FromBody] GetAgentTelLockStatusRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetAgentTelLockStatus(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.15 [BO] 帳房員工資料
        //15.15 Get Cage Details [BO] 帳房員工資料
        [ActionName("getCageDetails")]
        [HttpPost]
        public IHttpActionResult GetCageDetails([FromBody] GetCageDetailsRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetCageDetails(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.16 [BO] 帳房登入
        //15.16 Cage Login [BO] 帳房登入
        [ActionName("cageLogin")]
        [HttpPost]
        public IHttpActionResult CageLogin([FromBody] CageLoginRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.CageLogin(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.17 [BO] 電話操作 - 解鎖
        //15.17 Unlock Agent Tel [BO] 電話操作 - 解鎖
        [ActionName("unlockAgentTel")]
        [HttpPost]
        public IHttpActionResult UnlockAgentTel([FromBody] UnlockAgentTelRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.UnlockAgentTel(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 15.18 [BO] 電話操作 - 臨時驗證碼
        //15.18 Temp One Time Password [BO] 電話操作 - 臨時驗證碼
        [ActionName("tempOneTimePassword")]
        [HttpPost]
        public IHttpActionResult TempOneTimePassword([FromBody] TempOneTimePasswordRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.TempOneTimePassword(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 16.1 私密帳戶-獲取私密帳戶配置權限[APPS管理選單]
        //16.1 Get Private Account Config Permission 私密帳戶-獲取私密帳戶配置權限[APPS管理選單]
        [ActionName("getPrivateAccConfigPermission")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetPrivateAccConfigPermission([FromBody] GetPrivateAccConfigPermissionRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetPrivateAccConfigPermission(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 18.1 禮遇-獲取禮遇清單
        [ActionName("getGiftTranList")]
        [HttpPost]
        public IHttpActionResult GetGiftTranList([FromBody] GetGiftTranListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetGiftTranList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 18.2 禮遇-獲取會藉禮遇
        [ActionName("getGiftDisplayItemList")]
        [HttpPost]
        public IHttpActionResult GetGiftDisplayItemList([FromBody] GetGiftDisplayItemListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetGiftDisplayItemList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 18.3 禮遇-獲取禮遇明細
        [ActionName("getGiftTranDtl")]
        [HttpPost]
        public IHttpActionResult GetGiftTranDtl([FromBody] GetGiftTranDtlRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetGiftTranDtl(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 18.4 禮遇-設置換領禮遇
        [ActionName("setRedeemGift")]
        [HttpPost]
        public IHttpActionResult SetRedeemGift([FromBody] SetRedeemGiftRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.SetRedeemGift(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 18.5 禮遇-獲取禮遇列表圖標籤
        [ActionName("getGiftIcon")]
        [HttpPost]
        public IHttpActionResult GetGiftIcon([FromBody] GetGiftIconRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetGiftIcon(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 19.1 廣告-獲取首頁廣告
        [ActionName("getPost")]
        [HttpPost]
        public IHttpActionResult GetPost([FromBody] GetPostRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            string token = string.Empty;
            if (Request.Headers.Authorization != null) {
                token = Request.Headers.Authorization.Parameter;
            }
            var _rp = _dao.GetPost(pRt, token);
            return Ok(_rp);
        }
        #endregion

        #region 19.2 廣告-獲取啟動廣告
        [ActionName("getPopupPost")]
        [HttpPost]
        public IHttpActionResult GetPopupPost([FromBody] GetPopupPostRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            string token = string.Empty;
            if (Request.Headers.Authorization != null) {
                token = Request.Headers.Authorization.Parameter;
            }
            var _rp = _dao.GetPopupPost(pRt, token);
            return Ok(_rp);
        }
        #endregion

        #region 19.3 廣告-獲取廣告詳情
        [ActionName("getPostDetail")]
        [HttpPost]
        public IHttpActionResult GetPostDetail([FromBody] GetPostDetailRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            string token = string.Empty;
            if (Request.Headers.Authorization != null) {
                token = Request.Headers.Authorization.Parameter;
            }
            var _rp = _dao.GetPostDetail(pRt, token);
            return Ok(_rp);
        }
        #endregion

        #region 19.4 廣告-分享廣告
        [ActionName("sharePost")]
        [HttpPost]
        public IHttpActionResult SharePost([FromBody] SharePostRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            string token = string.Empty;
            if (Request.Headers.Authorization != null) {
                token = Request.Headers.Authorization.Parameter;
            }
            var _rp = _dao.SharePost(pRt, token);
            return Ok(_rp);
        }
        #endregion

        #region 20.1 客服-獲取用戶助理列表
        //20.1 Get Rocket Chat User List 客服-獲取用戶助理列表
        [ActionName("getRocketChatUserList")]
        [HttpPost]
        public IHttpActionResult GetRocketChatUserList([FromBody] GetRocketChatUserListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            string token = string.Empty;
            if (Request.Headers.Authorization != null) {
                token = Request.Headers.Authorization.Parameter;
            } else {
                token = pRt.pToken;
            }
            var _rp = _dao.GetRocketChatUserList(pRt, token);
            return Ok(_rp);
        }
        #endregion

        #region 20.2 客服-獲取跟進用戶列表
        //20.2 [Sunpeople] Get Rocket Chat Agent List 客服-獲取跟進用戶列表
        [ActionName("getRocketChatAgentList")]
        [HttpPost]
        public IHttpActionResult GetRocketChatAgentList([FromBody] GetRocketChatAgentListRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetRocketChatAgentList(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 20.3 客服-跟進人登入
        //20.3 [Sunpeople] Agent Follow Chat Login 客服-跟進人登入
        [ActionName("agentFollowChatLogin")]
        [HttpPost]
        public IHttpActionResult AgentFollowChatLogin([FromBody] AgentFollowChatLoginRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.AgentFollowChatLogin(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 20.4 客服-戶口登入
        //20.4 Agent Chat Login 客服-戶口登入
        [ActionName("agentChatLogin")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult AgentChatLogin([FromBody] AgentChatLoginRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            string token = string.Empty;
            if (Request.Headers.Authorization != null) {
                token = Request.Headers.Authorization.Parameter;
            }
            var _rp = _dao.AgentChatLogin(pRt, token);
            return Ok(_rp);
        }
        #endregion

        #region 30.1 推薦人戶口概況(概覽) [折算成HKD]
        //30.1 Get Referrer Summary Total in HKD 推薦人戶口概況(概覽) [折算成HKD]
        [ActionName("getReferrerSummaryTotInHKD")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetReferrerSummaryTotInHKD([FromBody] GetReferrerSummaryTotInHKDRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetReferrerSummaryTotInHKD(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 30.2 推薦人戶口概況-戶口回贈 (本月/上月)
        //30.2 Get Referrer Interest Detail 推薦人戶口概況-戶口回贈 (本月/上月)
        [ActionName("getReferrerInterestDetail")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetReferrerInterestDetail([FromBody] GetReferrerInterestDetailRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetReferrerInterestDetail(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 30.3 推薦人戶口概況-存款/回贈結餘
        //30.3 Get Referrer Bal 推薦人戶口概況-存款/回贈結餘
        [ActionName("getReferrerBal")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetReferrerBal([FromBody] GetReferrerBalRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetReferrerBal(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 30.4 推薦人戶口概況-存款回贈結餘明細
        //30.4 Get Referrer Chip Tran Detail 推薦人戶口概況-存款回贈結餘明細
        [ActionName("getReferrerChipTranDetail")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetReferrerChipTranDetail([FromBody] GetReferrerChipTranDetailRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetReferrerChipTranDetail(pRt);
            return Ok(_rp);
        }
        #endregion

        #region 30.5 推薦人戶口概況-戶口積分/消費概況
        //30.5 Get Referrer Point 推薦人戶口概況-戶口積分/消費概況
        [ActionName("getReferrerPoint")]
        [HttpPost]
        [JwtAuthActionFilter]
        public IHttpActionResult GetReferrerPoint([FromBody] GetReferrerPointRt pRt) {
            DataAccessObject _dao = new DataAccessObject();
            var _rp = _dao.GetReferrerPoint(pRt);
            return Ok(_rp);
        }
        #endregion
    }
}
