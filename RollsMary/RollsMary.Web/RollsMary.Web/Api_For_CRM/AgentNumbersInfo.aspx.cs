using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
//using RollsMary.Data.DataContext.AgentContext;
//using RollsMary.Data.DataContext.SettlementContext;
//using RollsMary.Data.DataContext.MasterContext;
//using RollsMary.Data.DataContext.CreditControlContext;
//using RollsMary.Data.RequestModels.Agent;
//using RollsMary.Data.DataContext.MarkerContext;
//using RollsMary.Data.DataContext.ReportContext;
//using RollsMary.Data.RequestModels.CreditControl;
using RollsMary.Web.Helpers;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Globalization;
using System.Linq;
using System.Web.UI.WebControls;
using System.Xml.Linq;
//using RollsMary.Data.RequestModels.Settlement;
//using RollsMary.Data.RequestModels.Master;

namespace RollsMary.Web.Api_For_CRM {
    public partial class AgentNumbersInfo : System.Web.UI.Page {
        //Data.Infos.Base.BaseInfo _baseInfo = new Data.Infos.Base.BaseInfo();
        //Data.Infos.Agent.AgentInfo _agentInfo = new Data.Infos.Agent.AgentInfo();
        //ReportInfo _webApiInfo = new ReportInfo();
        //Data.Infos.Marker.MarkerInfo _markerInfo = new Data.Infos.Marker.MarkerInfo();
        //Data.Infos.Master.MasterInfo _masterInfo = new Data.Infos.Master.MasterInfo();
        //Data.Infos.Core.CoreInfo _coreInfo = new Data.Infos.Core.CoreInfo();
        //Data.Infos.Settlement.SettlementInfo _settleInfo = new Data.Infos.Settlement.SettlementInfo();
        //Data.Infos.CreditControl.CreditControlInfo _creditControlInfo = new Data.Infos.CreditControl.CreditControlInfo();
        Data.Infos.WebApi.WebApiInfo _webApiInfo = new Data.Infos.WebApi.WebApiInfo();
        ApiUtil _util = new ApiUtil();

        NameValueCollection __valCollect;
        XElement __responseXml = new XElement("Empty");

        string __systemId = String.Empty;
        string __licenseKey = String.Empty;
        string __apiName = String.Empty;
        string __agentCode = String.Empty;
        string __cardNo = String.Empty;
        string __yearMth = String.Empty;
        string __fmYearMth = String.Empty;
        string __toYearMth = String.Empty;
        string __yearMonth = String.Empty;
        char __isChildAgentIncluded = 'N';
        string __agentCodeIn = String.Empty;
        string __type = String.Empty;
        int __compNo = 0;
        string __cageCodeIn = string.Empty;
        string __dept = String.Empty;
        decimal __amount;
        bool __hasAmount = false;
        DateTime __expDateTime = DateTime.MinValue;
        int __drinkGrp = 0;
        string __expType = String.Empty;
        DateTime __fDate = DateTime.MinValue;
        DateTime __tDate = DateTime.MinValue;
        string __year = String.Empty;
        string __season = String.Empty;
        string __matchTarget = "";
        decimal __moreThan = 0;
        decimal __lessThan = 99999999999999;
        string __condition = "1";
        int? __errCode = 0;
        string __errMsg = String.Empty;
        //int __pageSize = 0;
        int __page = 0;

        protected void Page_Load(object sender, EventArgs e) {
            DateTime __startCallDate = DateTime.Now;
            WebApiLogUtil _logUtil = new WebApiLogUtil();
            if (!IsPostBack) {
                try {
                    __startCallDate = DateTime.Now;
                    string _postData = string.Empty;
                    if (Request.Form.Count > 0) {
                        __valCollect = Request.Form;
                        foreach (string _key in Request.Form.AllKeys) {
                            _postData += string.Format("{0}={1}&", _key, Request.Form.GetValues(_key)[0]);
                        }
                    } else
                        __valCollect = SysUtil.Decrpt_And_Convert(Request.RawUrl, false);

                    if (__valCollect["systemId"] is string) __systemId = __valCollect["systemId"].ToString();
                    if (__valCollect["licenseKey"] is string) __licenseKey = __valCollect["licenseKey"].ToString();
                    if (__valCollect["apiName"] is string) __apiName = __valCollect["apiName"].ToString();
                    if (__valCollect["agentCode"] is string) __agentCode = __valCollect["agentCode"].ToString();
                    if (__valCollect["cardNo"] is string) __cardNo = __valCollect["cardNo"].ToString();
                    if (__valCollect["yearMth"] is string) __yearMth = __valCollect["yearMth"].ToString();
                    if (__valCollect["fmYearMth"] is string) __fmYearMth = __valCollect["fmYearMth"].ToString();
                    if (__valCollect["toYearMth"] is string) __toYearMth = __valCollect["toYearMth"].ToString();
                    if (__valCollect["yearMonth"] is string) __yearMonth = __valCollect["yearMonth"].ToString();
                    if (__valCollect["compNo"] is string) int.TryParse(__valCollect["compNo"].ToString(), out __compNo);
                    if (__valCollect["isChildAgentIncluded"] is string) char.TryParse(__valCollect["isChildAgentIncluded"].ToString(), out __isChildAgentIncluded);
                    if (__valCollect["dept"] is string) __dept = __valCollect["dept"].ToString();
                    if (__valCollect["amount"] is string) __hasAmount = decimal.TryParse(__valCollect["amount"].ToString(), out __amount);
                    if (__valCollect["expDateTime"] is string) DateTime.TryParse(__valCollect["expDateTime"].ToString(), out __expDateTime);
                    if (__valCollect["drinkGrp"] is string) int.TryParse(__valCollect["drinkGrp"].ToString(), out __drinkGrp);
                    if (__valCollect["expType"] is string) __expType = __valCollect["expType"].ToString();
                    if (__valCollect["agentCodeIn"] is string) __agentCodeIn = __valCollect["agentCodeIn"].ToString();
                    if (__valCollect["CapitalAmount"] is string) __hasAmount = decimal.TryParse(__valCollect["CapitalAmount"].ToString(), out __amount);
                    if (__valCollect["CreditAmount"] is string) __hasAmount = decimal.TryParse(__valCollect["CreditAmount"].ToString(), out __amount);
                    if (__valCollect["fromDate"] is string) DateTime.TryParse(__valCollect["fromDate"].ToString(), out __fDate);
                    if (__valCollect["toDate"] is string) DateTime.TryParse(__valCollect["toDate"].ToString(), out __tDate);
                    if (__valCollect["year"] is string) __year = __valCollect["year"].ToString();
                    if (__valCollect["season"] is string) __season = __valCollect["season"].ToString();
                    if (__valCollect["type"] is string) __type = __valCollect["type"].ToString();
                    //if (__valCollect["pageSize"] is string) Int32.TryParse(__valCollect["pageSize"].ToString(), out  __pageSize);
                    if (__valCollect["page"] is string) Int32.TryParse(__valCollect["page"].ToString(), out __page);
                    if (__valCollect["matchTarget"] is string) __matchTarget = __valCollect["matchTarget"].ToString();
                    if (__valCollect["moreThan"] is string) decimal.TryParse(__valCollect["moreThan"].ToString(), out __moreThan);
                    if (__valCollect["lessThan"] is string) decimal.TryParse(__valCollect["lessThan"].ToString(), out __lessThan);
                    if (__valCollect["condition"] is string) __condition = __valCollect["condition"].ToString();

                    //WriteApiLogRt _log = new WriteApiLogRt() {
                    //    pCompNo = 99,
                    //    pApiName = __apiName,
                    //    pSrc = "CRM",
                    //    pPostData = _postData,
                    //    pTranType = "I",
                    //    pFailCnt = 0,
                    //    pStatus = "O",
                    //    pQueryStr = SysUtil.Decrpt_And_ConvertToString(Request.RawUrl, false),
                    //};

                    if (SysUtil.IsApiLicense_Ok(__systemId, __licenseKey) || true) {
                        _util.HttpContextCurrentAppSet("gbFromUO", "Y");

                        if (string.IsNullOrEmpty(__agentCode) && !string.IsNullOrEmpty(__cardNo)) {
                            List<GetAgentBySmartCardResult> _mAgent = _webApiInfo.GetAgentBySmartCard(new GetAgentBySmartCardRt() { pCardNo = __cardNo }, ref __errMsg);
                            if (_mAgent.Any()) {
                                __agentCode = _mAgent.FirstOrDefault().wAgentCode;
                            }
                        }

                        switch (__apiName) {
                            case "AgentSummary":
                                GetAgentSummary();
                                break;
                            case "Latest3MonthsRolling":
                                GetLatest3MonthsRolling();
                                break;
                            case "AgentRemark":
                                GetAgentRemark();
                                break;
                            case "HasEnoughPoints":
                                GetHasEnoughPoints();
                                break;
                            case "FoodDrinkBal":
                                GetFoodDrinkBal();
                                break;
                            case "MonthlyRollingWinLose":
                                GetMonthlyRollingWinLoss();
                                break;
                            case "GetAgentFirstCheckInInfo": //列出某日期之間內開場時累計加彩大於輸入值的戶口
                                GetAgentFirstCheckInInfo();
                                break;
                            case "GetAgentCheckInList": //列出某日期之間輸入戶口的開場紀錄
                                GetAgentCheckInList();
                                break;
                            case "GetCompanyList":
                                GetCompanyList();
                                break;
                            case "VIPSubstandardRolling": // C1 VIP轉碼不達標
                                GetVIPSubstandardRolling();
                                break;
                            case "AgentCheckInRanking": // C2 有批額入場次數排名
                                GetAgentCheckInRanking();
                                break;
                            case "AgentCheckInRolling": // C3 有批額轉碼排名
                                GetAgentCheckInRolling();
                                break;
                            case "AgentHasCreditNoRolling": // C4 有額無過期無用名單
                                GetAgentHasCreditNoRolling();
                                break;
                            case "AgentRollingToCreditRatio": // C5 借貸戶口轉碼倍數表
                                GetAgentRollingToCreditRatio();
                                break;
                            case "AgentHasCreditRolling": // C6 已批玩家戶口名單
                                GetAgentHasCreditRolling();
                                break;
                            case "AgentHasCreditSummary": // C7 戶口額度變化及數量
                                GetAgentHasCreditSummary();
                                break;
                            case "AgentLikeAccountRolling": // C8 信貸戶口有太陽城內其他戶口批額及簽帳名單
                                GetAgentLikeAccountRolling();
                                break;
                            case "AgentNoCreditSummary": // NC1 無批額戶口入場總表
                                GetAgentNoCreditSummary();
                                break;
                            case "AgentNoCreditHasInterestHasRolling": // NC2 月息出碼無批額
                                GetAgentNoCreditHasInterestHasRolling();
                                break;
                            case "AgentNoCreditHighCapital": // NC3 高額入場無批額名單
                                GetAgentNoCreditHighCapital();
                                break;
                            case "AgentNoCreditRollingOver10M": // NC4 無批額轉碼過億
                                GetAgentNoCreditRollingOver10M();
                                break;
                            case "AgentNoCreditRollingRanking":
                                GetAgentNoCreditRollingRanking(); // NC5 月新開戶轉碼
                                break;
                            case "AgentRollingUpDown": // J2 批M首月轉碼
                                GetAgentRollingUpDown();
                                break;
                            case "AgentOutstandingIOU": // J3 批M首月轉碼
                                GetAgentOutstandingIOU();
                                break;
                            case "AgentFirstMarkerRolling": // J8 批M首月轉碼
                                GetAgentFirstMarkerRolling();
                                break;
                            case "AgentOperateExternal": // J10 每周私營報表
                                GetAgentOperateExternal();
                                break;
                            case "AgentRollingNewRecord": // J12 累積每月轉碼破紀錄名單
                                GetAgentRollingNewRecord();
                                break;
                            case "SingleAgentInfo": // J1 跟進中約見名單  J4 批額及跟進事項 J5 建議飯局名單 J6 禮遇名單及金額 J11 發信及致電之名單跟進報告 
                                GetAgentSingleInfo();
                                break;
                            case "AgentCreditHistory": // 代理批額
                                GetAgentCreditHistory();
                                break;
                            case "AgentCredit": // Agent Evaluate Credit
                                GetAgentCredit();
                                break;
                            case "AgentEvaluateRolling": // Agent Evaluate Rolling
                                GetAgentEvaluateRolling();
                                break;
                            case "AgentEvaluateRollingPeriod": // Agent Evaluate Rolling Period
                                GetAgentEvaluateRollingPeriod();
                                break;
                            case "AgentEvaluateCommissionPeriod": // Agent Evaluate Commission
                                GetAgentEvaluateCommissionPeriod();
                                break;
                            case "AgentEvaluateExpensePeriod": // Agent Evaluate Expense Period
                                GetAgentEvaluateExpensePeriod();
                                break;
                            case "AgentEvaluateSavingPeriod": // Agent Evaluate Saving Period
                                GetAgentEvaluateSavingPeriod();
                                break;
                            case "AgentEvaluateMarker": //Agent Evaluate Marker
                                GetAgentEvaluateMarker();
                                break;
                            case "AgentEvaluatePaymentMethodHistory": //Agent Evaluate Payment Method History
                                GetAgentEvaluatePaymentMethodHistory();
                                break;
                            case "AgentEvaluateMarkerHistoryPeriod": // Agent Evaluate Marker History Period
                                GetAgentEvaluateMarkerHistoryPeriod();
                                break;
                            case "AgentEvaluateLikeAccount": // Agent Evaluate Like Account
                                GetAgentEvaluateLikeAccount();
                                break;
                            case "AgentEvaluateOperateorForeign": // Agent Evaluate Operate or Foreign Count
                                GetAgentEvaluateOperateorForeign();
                                break;
                            case "GetSubstandardVIPRollingAgent": //VIP轉碼不達標 (舊)
                                GetSubstandardVIPRollingAgent();
                                break;
                            case "GetAgentHasRollingNoCredit": //月息出碼無批額 (舊)
                                GetAgentHasRollingNoCredit();
                                break;
                            case "GetAgentRolling3Months": //非VIP連續三個月轉碼 (舊)
                                GetAgentRolling3Months();
                                break;
                            case "GetMonthlyActiveAgent": //活躍戶口 (舊)
                                GetMonthlyActiveAgent();
                                break;
                            case "GetAgentWinLossTop20": //輸贏排名 (舊)
                                GetAgentWinLossTop20();
                                break;
                            case "GetAgentHighCapitalNoCredit": //大額入場無批額名單 (舊)
                                GetAgentHighCapitalNoCredit();
                                break;
                            case "GetSubstandardAgentCreditOver1M": //有批額超過1個月無買碼入場名單 (舊)
                                GetSubstandardAgentCreditOver1M();
                                break;
                            case "GetAgentCreditOver100KRollUnder1M": //批額1千不達標 (舊)
                                GetAgentCreditOver100KRollUnder1M();
                                break;
                            case "GetAgentRollingOver10MNoCredit": //無批額轉碼過億 (舊)
                                GetAgentRollingOver10MNoCredit();
                                break;
                            case "GetNewAgentRollingRanking": //每週新開戶口 (舊)
                                GetNewAgentRollingRanking();
                                break;
                            case "GetAgentBookingProgressive": //業務進步約見名單 (舊)
                                GetAgentBookingProgressive();
                                break;
                            case "GetAgentBookingRegressive": //業績下跌 (舊)
                                GetAgentBookingRegressive();
                                break;
                            case "GetMarkerOutstandingAppointment": //欠M約見名單 (舊)
                                GetMarkerOutstandingAppointment();
                                break;
                            case "GetNoMarkerList": //停M名單 (舊)
                                GetNoMarkerList();
                                break;
                            case "GetLatest30DaysFirstMarkerAccount": //30天內首次批M戶口轉碼情況 (舊)
                                GetLatest30DaysFirstMarkerAccount();
                                break;
                            case "GetCreditAndRollingList": //已批額玩家戶口及轉碼 (舊)
                                GetCreditAndRollingList();
                                break;
                            case "GetFollowZZSAccount": //員工介紹ZZS戶口跟進 (舊)
                                GetFollowZZSAccount();
                                break;
                            case "GetAgentCreditAmount": //批碼金額及戶口 (舊)
                                GetAgentCreditAmount();
                                break;
                            case "GetNewAgentCreditRolling": // 新批玩家戶口及轉碼 (舊)
                                GetNewAgentCreditRolling();
                                break;
                            case "GetAgentChipBookMoreThanMarker": // 每月存款大於過期marker
                                GetAgentChipBookMoreThanMarker();
                                break;
                            case "GetAgentRemittanceTranPeriod": // 匯款記錄
                                GetAgentRemittanceTranPeriod();
                                break;
                            case "GetPlaceAgentCount": // 入場人數
                                GetPlaceAgentCount();
                                break;
                            case "UpdateAgentAssistance": // 更新代理負責人
                                UpdateAgentAssistance();
                                break;
                            case "MarketingAgentSummary": // Marketing Agent Summary
                                GetMarketingAgentSummary();
                                break;
                            case "MarketingRollingAgent": // Marketing Rolling Agent
                                GetMarketingAgentRolling();
                                break;
                            case "MarketingCreditAgent": // Marketing Credit Agent
                                GetMarketingAgentCredit();
                                break;
                            case "MarketingMthInterestAgent": // Marketing MthInterest Agent
                                GetMarketingAgentMonthlyInterest();
                                break;
                            case "MarketingAgentByWinLoss": // Find Agent By Winloss range + data range
                                GetMarketingAgentByWinLoss();
                                break;
                            case "MarketingAgentByCapital": // Find Agent By Winloss range + data range
                                GetMarketingAgentByCapital();
                                break;
                            case "Latest3MonthsRollingLoc": // Find Last 3 Months Rolling + CheckIn count group by Location
                                GetLatest3MonthsRollingLoc();
                                break;
                            default:
                                __errCode = 1;
                                __errMsg = "API " + __apiName + " has not found.";
                                break;
                        }
                    } else {
                        __errCode = 1;
                        __errMsg = "No Access Right";
                    }

                    if (__errCode != 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", __errMsg),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME))
                                        );
                    }

                    //_log.pResponse = __responseXml.ToString();

                    //_webApiInfo.WriteApiLog(_log, ref __errCode, ref __errMsg);

                    //LogApi
                    _logUtil.LogApi("API_CRM", "AgentNumbersInfo", __apiName, __startCallDate, __valCollect, __responseXml);

                    Response.Write(__responseXml.ToString());
                } catch (Exception ex) {
                    __errCode = 1;
                    __errMsg = ex.Message;
                    __responseXml = new XElement("result",
                                      new XElement("Code", __errCode),
                                      new XElement("Msg", __errMsg),
                                      new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME))
                                      );
                    //LogApi
                    _logUtil.LogApi("API_CRM", "AgentNumbersInfo", __apiName, __startCallDate, __valCollect, string.Empty, ex);

                    //return
                    Response.Write(__responseXml.ToString());
                }
            }
        }

        private void GetFoodDrinkBal() {
            if ((string.IsNullOrEmpty(__agentCodeIn) && __compNo == 0)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                if (string.IsNullOrEmpty(__yearMth))
                    __yearMth = "";
                List<GetFoodDrinkBalByDrinkGrpResult> results = _webApiInfo.GetFoodDrinkBalByDrinkGrp(
                    new GetFoodDrinkBalByDrinkGrpRt() {
                        pAgentCodeIn = __agentCodeIn,
                        pCompNo = __compNo,
                        pYearMth = __yearMth,
                        pLocationGrp = String.Empty
                    }, ref __errMsg);

                if (__errCode == 0) {

                    //foreach (spqGetFoodDrinkBalByDrinkGrpResult result in results) {
                    if (results.Count == 2) {
                        decimal? _wBonusPoints = 0;
                        decimal? _currFDShareAmt = 0;
                        decimal? _nextFDShareAmt = 0;
                        decimal? _currFDNonShareAmt = 0;
                        decimal? _nextFDNonShareAmt = 0;
                        _wBonusPoints = (results[0].wBonusPoints.HasValue ? results[0].wBonusPoints.Value : 0);

                        #region Share Points

                        if (_wBonusPoints - (results[0].wExpAmount.HasValue ? results[0].wExpAmount.Value : 0)
                                - (results[0].wCardExpAmountInt.HasValue ? results[0].wCardExpAmountInt.Value : 0)
                                - (results[0].wCardExpAmountExt.HasValue ? results[0].wCardExpAmountExt.Value : 0) > 0) {
                            _currFDShareAmt = (results[0].wBFDrinkAmount.HasValue ? results[0].wBFDrinkAmount.Value : 0);
                            _nextFDShareAmt = (results[0].wBFDrinkAmount.HasValue ? results[0].wBFDrinkAmount.Value : 0)
                                + (results[0].wDrinkShareAmount.HasValue ? results[0].wDrinkShareAmount.Value : 0);

                            _wBonusPoints = _wBonusPoints
                                - (results[0].wExpAmount.HasValue ? results[0].wExpAmount.Value : 0)
                                - (results[0].wCardExpAmountInt.HasValue ? results[0].wCardExpAmountInt.Value : 0)
                                - (results[0].wCardExpAmountExt.HasValue ? results[0].wCardExpAmountExt.Value : 0);
                        } else {
                            _currFDShareAmt = (results[0].wBFDrinkAmount.HasValue ? results[0].wBFDrinkAmount.Value : 0)
                                - (results[0].wExpAmount.HasValue ? results[0].wExpAmount.Value : 0)
                                - (results[0].wCardExpAmountInt.HasValue ? results[0].wCardExpAmountInt.Value : 0)
                                - (results[0].wCardExpAmountExt.HasValue ? results[0].wCardExpAmountExt.Value : 0)
                                + _wBonusPoints;

                            _nextFDShareAmt = (results[0].wBFDrinkAmount.HasValue ? results[0].wBFDrinkAmount.Value : 0)
                                + (results[0].wDrinkShareAmount.HasValue ? results[0].wDrinkShareAmount.Value : 0)
                                - (results[0].wExpAmount.HasValue ? results[0].wExpAmount.Value : 0)
                                - (results[0].wCardExpAmountInt.HasValue ? results[0].wCardExpAmountInt.Value : 0)
                                - (results[0].wCardExpAmountExt.HasValue ? results[0].wCardExpAmountExt.Value : 0)
                                + _wBonusPoints;

                            _wBonusPoints = 0;
                        }

                        #endregion

                        #region Non Share Points

                        if (_wBonusPoints - (results[1].wExpAmount.HasValue ? results[1].wExpAmount.Value : 0)
                                - (results[1].wCardExpAmountInt.HasValue ? results[1].wCardExpAmountInt.Value : 0)
                                - (results[1].wCardExpAmountExt.HasValue ? results[1].wCardExpAmountExt.Value : 0) > 0) {
                            _currFDNonShareAmt = (results[1].wBFDrinkAmount.HasValue ? results[1].wBFDrinkAmount.Value : 0);
                            _nextFDNonShareAmt = (results[1].wBFDrinkAmount.HasValue ? results[1].wBFDrinkAmount.Value : 0)
                                + (results[1].wDrinkShareAmount.HasValue ? results[1].wDrinkShareAmount.Value : 0);
                        } else {
                            _currFDNonShareAmt = (results[1].wBFDrinkAmount.HasValue ? results[1].wBFDrinkAmount.Value : 0)
                                - (results[1].wExpAmount.HasValue ? results[1].wExpAmount.Value : 0)
                                - (results[1].wCardExpAmountInt.HasValue ? results[1].wCardExpAmountInt.Value : 0)
                                - (results[1].wCardExpAmountExt.HasValue ? results[1].wCardExpAmountExt.Value : 0)
                                + _wBonusPoints;

                            _nextFDNonShareAmt = (results[1].wBFDrinkAmount.HasValue ? results[1].wBFDrinkAmount.Value : 0)
                                + (results[1].wDrinkShareAmount.HasValue ? results[1].wDrinkShareAmount.Value : 0)
                                - (results[1].wExpAmount.HasValue ? results[1].wExpAmount.Value : 0)
                                - (results[1].wCardExpAmountInt.HasValue ? results[1].wCardExpAmountInt.Value : 0)
                                - (results[1].wCardExpAmountExt.HasValue ? results[1].wCardExpAmountExt.Value : 0)
                                + _wBonusPoints;
                        }

                        #endregion

                        __responseXml = new XElement("results",

                            //new XElement("DrinkGrp0", results[0].RowID),
                            new XElement("CurrFDshareAmt", _currFDShareAmt),
                            new XElement("NextFDshareAmt", _nextFDShareAmt),
                             //new XElement("CurrFDshareAmt",
                             //    (results[0].wBFDrinkAmount.HasValue ? results[0].wBFDrinkAmount.Value : 0)
                             //    - (results[0].wExpAmount.HasValue ? results[0].wExpAmount.Value : 0)
                             //    - (results[0].wCardExpAmountInt.HasValue ? results[0].wCardExpAmountInt.Value : 0)
                             //    - (results[0].wCardExpAmountExt.HasValue ? results[0].wCardExpAmountExt.Value : 0)),
                             // new XElement("NextFDshareAmt",
                             //      (results[0].wBFDrinkAmount.HasValue ? results[0].wBFDrinkAmount.Value : 0)
                             //    + (results[0].wDrinkShareAmount.HasValue ? results[0].wDrinkShareAmount.Value : 0)
                             //    - (results[0].wExpAmount.HasValue ? results[0].wExpAmount.Value : 0)
                             //    - (results[0].wCardExpAmountInt.HasValue ? results[0].wCardExpAmountInt.Value : 0)
                             //    - (results[0].wCardExpAmountExt.HasValue ? results[0].wCardExpAmountExt.Value : 0)),
                             new XElement("BFDrinkShareAmt", results[0].wBFDrinkAmount),
                             new XElement("DrinkShareAmt", results[0].wDrinkShareAmount),
                             new XElement("ExpShareAmt", results[0].wExpAmount),
                             new XElement("CardExpIntAmt", results[0].wCardExpAmountInt),
                             new XElement("CardExpIntExt", results[0].wCardExpAmountExt),
                            //new XElement("DrinkGrp1", results[1].RowID),
                            new XElement("CurrFDnonshareAmt", _currFDNonShareAmt),
                            new XElement("NextFDnonshareAmt", _nextFDNonShareAmt),
                             //new XElement("CurrFDnonshareAmt",
                             //    (results[1].wBFDrinkAmount.HasValue ? results[1].wBFDrinkAmount.Value : 0)
                             //    - (results[1].wExpAmount.HasValue ? results[1].wExpAmount.Value : 0)
                             //    - (results[1].wCardExpAmountInt.HasValue ? results[1].wCardExpAmountInt.Value : 0)
                             //    - (results[1].wCardExpAmountExt.HasValue ? results[1].wCardExpAmountExt.Value : 0)),
                             // new XElement("NextFDnonshareAmt",
                             //      (results[1].wBFDrinkAmount.HasValue ? results[1].wBFDrinkAmount.Value : 0)
                             //    + (results[1].wDrinkShareAmount.HasValue ? results[1].wDrinkShareAmount.Value : 0)
                             //    - (results[1].wExpAmount.HasValue ? results[1].wExpAmount.Value : 0)
                             //    - (results[1].wCardExpAmountInt.HasValue ? results[1].wCardExpAmountInt.Value : 0)
                             //    - (results[1].wCardExpAmountExt.HasValue ? results[1].wCardExpAmountExt.Value : 0)),
                             new XElement("BFDrinknonShareAmt", results[1].wBFDrinkAmount),
                             new XElement("DrinknonShareAmt", results[1].wDrinkShareAmount),
                             new XElement("ExpnonShareAmt", results[1].wExpAmount),
                             new XElement("CardExpIntnonShareAmt", results[1].wCardExpAmountInt),
                             new XElement("CardExpIntnonShareExt", results[1].wCardExpAmountExt),
                             new XElement("CommAmt", results.Sum(p => p.wCommAmount)),
                             new XElement("BFExpAmt", results.Sum(p => p.wBFExpAmount)),
                             new XElement("SubBFExpAmt", results.Sum(p => p.wCommAmount) - results.Sum(p => p.wBFExpAmount)),
                             new XElement("BonusPoints", results[0].wBonusPoints));
                    }

                }
            }
        }

        private void GetAgentSummary() {
            if ((string.IsNullOrEmpty(__agentCode) && string.IsNullOrEmpty(__cardNo)) || __yearMth.Length != 6) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<RollsMary.Data.DataContext.WebApiContext.GetAgentSummary_AmountByCageResult> _result = _webApiInfo.GetAgentSummary_AmountByCageByAgentCode(
                    new GetAgentSummary_AmountByCageByAgentCodeRt() {
                        pAgentCode = __agentCode,
                        pYearMth = __yearMth,
                        pShowPlaceInfo = "Y"
                    }, ref __errMsg);

                List<GetSettleItemSet_AgentResult> _itemSet = _webApiInfo.GetSettleItemSet_Agent(new GetSettleItemSet_AgentRt() { pAgentCode = __agentCode, pYearMth = __yearMth },
                    ref __errMsg);
                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("CompNo", p.wCompNo),
                                            new XElement("CompCName", p.wCompCName),
                                            new XElement("RollingAmount", Math.Round(p.wRollingAmount ?? 0, 2, MidpointRounding.AwayFromZero)),
                                            new XElement("ChipCardAmount", Math.Round(p.wBAmount ?? 0, 2, MidpointRounding.AwayFromZero)),
                                            new XElement("IOUAmount", Math.Round(p.wIOUAmount ?? 0, 2, MidpointRounding.AwayFromZero)),
                                            new XElement("ExpAmount", Math.Round(p.wExpAmount ?? 0, 2, MidpointRounding.AwayFromZero)),
                                            new XElement("ExpAmountUO", Math.Round(p.wExpAmountUO ?? 0, 2, MidpointRounding.AwayFromZero)),
                                            new XElement("DrinkShareAmount", Math.Round(p.wDrinkShareAmount ?? 0, 2, MidpointRounding.AwayFromZero)),
                                            new XElement("DrinkNonShareAmount", Math.Round(p.wDrinkNonShareAmount ?? 0, 2, MidpointRounding.AwayFromZero)),
                                            new XElement("BFDrinkAmount", Math.Round(p.wBFDrinkAmount ?? 0, 2, MidpointRounding.AwayFromZero)),
                                            new XElement("BFExpAmount", Math.Round(p.wBFExpAmount ?? 0, 2, MidpointRounding.AwayFromZero)),
                                            new XElement("CommAmount", Math.Round(p.wCommAmount ?? 0, 2, MidpointRounding.AwayFromZero)),
                                            new XElement("HoldChipAmt", Math.Round(p.wHoldChipAmt ?? 0, 2, MidpointRounding.AwayFromZero)),
                                            new XElement("EntryStatus", p.wEntryStatus),
                                            new XElement("Introducer", p.wIntroducer),
                                            new XElement("LstEntryDate", p.wLstEntryDate.HasValue ? p.wLstEntryDate.Value.ToString(ConstantString.STR_DATETIME) : ""),
                                            new XElement("MthEntryCount", p.wMthEntryCount),
                                            new XElement("Lst30DayEntryCount", p.wLst30DayEntryCount),
                                            new XElement("CommissionRemark",
                                                (from q in _itemSet
                                                 where p.wCompNo == 0 || q.wCompNo == p.wCompNo
                                                 select new XElement("Comp",
                                                    new XElement("CompNo", q.wCompNo),
                                                    new XElement("RollType", q.wRollTypeCode),
                                                    new XElement("Remark", (string.IsNullOrEmpty(q.wRemark) ? "" : q.wRemark))
                                                    )))
                                            ));
                }
            }
        }

        //solely rolling amount
        private void GetLatest3MonthsRolling() {
            if ((string.IsNullOrEmpty(__agentCode))) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRollingLatest3MonthsResult> _result
                    = _webApiInfo.GetRollingLatest3Months(new GetRollingLatest3MonthsRt() { pAgentCode = __agentCode, pIncludeChildAgents = __isChildAgentIncluded.ToString() }, ref __errMsg);


                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("Year", p.wYear),
                                            new XElement("Month", p.wMonth),
                                            new XElement("wRolling", Math.Round(p.wRolling ?? 0, 0, MidpointRounding.AwayFromZero)),
                                            new XElement("wRollingForeignCage", Math.Round(p.wRolling_FC ?? 0, 0, MidpointRounding.AwayFromZero)),
                                            new XElement("wRollingForeign", Math.Round(p.wRolling_F ?? 0, 0, MidpointRounding.AwayFromZero)),
                                            new XElement("wRollingOperate", Math.Round(p.wRolling_Y ?? 0, 0, MidpointRounding.AwayFromZero)),
                                            new XElement("wIOUReturn", Math.Round(p.wIOURtn ?? 0, 0, MidpointRounding.AwayFromZero))
                                            ));
                }
            }
        }

        private void GetAgentRemark() {
            if ((string.IsNullOrEmpty(__agentCode))) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetAgentRemarkHis_ForCRMResult> _result
                    = _webApiInfo.GetAgentRemarkHis_ForCRM(new GetAgentRemarkHis_ForCRMRt() { pAgentCode = __agentCode, pLocation = __dept, pForCompNo = __compNo }, ref __errMsg);

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("AgentCodeDisplay", p.wAgentCode_Display),
                                            new XElement("CreateDatetime", p.wCurDateTime.ToString(ConstantString.STR_DATETIME)),
                                            new XElement("Importance", p.wImportance),
                                            new XElement("ExpiryDatetime", p.wExpireDatetime == null ? "" : p.wExpireDatetime.Value.ToString(ConstantString.STR_DATETIME)),
                                            new XElement("Remark", p.wRemark),
                                            new XElement("CrtBy", p.wCrtByCName)
                                            ));
                }
            }
        }

        private void GetHasEnoughPoints() {
            if ((string.IsNullOrEmpty(__cardNo)) || __expDateTime == DateTime.MinValue || (!__hasAmount)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else if (false) {
                // check elite card exsists
            } else {
                decimal _result = _webApiInfo.GetExpenseOsCreditByCard(
                        new GetExpenseOsCreditByCardRt() {
                            pCompNo = __compNo,
                            pCageCodeIn = __cageCodeIn,
                            pCardNo = __cardNo,
                            pType = "ELITE",
                            pYearMth = null,
                            pExpDatetime = __expDateTime,
                            pExpType = "I",
                            pExpense = __amount
                        }, ref __errCode, ref __errMsg) ?? 0;

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", 1),
                                    new XElement("Data",
                                            new XElement("IsEnough", _result >= 0 ? "Y" : "N")
                                            ));
                }
            }
        }

        private void GetMonthlyRollingWinLoss() {
            if (string.IsNullOrEmpty(__agentCodeIn) || string.IsNullOrEmpty(__yearMonth) || __yearMonth.Length != 6) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetCRMMonthlyRollingWinLossResult> _result = _webApiInfo.GetCRMMonthlyRollingWinLoss(
                    new GetCRMMonthlyRollingWinLossRt() { pAgentCodeIn = __agentCodeIn, pYear = __yearMonth.Substring(0, 4), pMonth = __yearMonth.Substring(4, 2) }, ref __errMsg);//[spq].[GetCRMMonthlyRollingWinLoss]

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                           new XElement("Rolling", p.wRollingAmount.ToString("#,##0.####")),
                                           new XElement("Winloss", p.wWinloss.ToString("#,##0.####"))
                                           ));
                }
            }
        }

        //列出某日期之間內開場時累計加彩大於輸入值的戶口
        private void GetAgentFirstCheckInInfo() {
            if (!__hasAmount) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptAgentFirstCheckInInfoResult> _result = _webApiInfo.GetAgentFirstCheckInInfo(__amount, "", "", __fDate, __tDate, "H", "");

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("AgentCode", p.wAgentCode),
                                            new XElement("CapitalAmount", Math.Round(p.wCapitalAmt ?? 0, 0, MidpointRounding.AwayFromZero)),
                                            new XElement("LastCheckInDateTime", Convert.ToDateTime(p.wInDateTime).ToString(ConstantString.STR_DATEMINUTE)),
                                            new XElement("YearMonth", p.wYearMth),
                                            new XElement("CurrentMthCheckInCount", p.wMthOpenCnt),
                                            new XElement("TotalCheckInCount", p.wTotOpenCnt),
                                            new XElement("WinLoss", p.wWinLoss),
                                            new XElement("CreditAmount", p.wCreditAmt)
                                            ));
                }
            }
        }

        //列出某日期之間輸入戶口的開場紀錄
        private void GetAgentCheckInList() {
            if ((string.IsNullOrEmpty(__agentCode))) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                __agentCodeIn = "";
                List<GetAgentByCodeResult> _mAgent = _webApiInfo.GetAgentByCode(new GetAgentByCodeRt() { pAgentCode = __agentCode, pLineGrp = "" }, ref __errMsg);
                if (_mAgent.Any()) {
                    __agentCodeIn = _mAgent.FirstOrDefault().wAgentCodeIn;
                }

                List<GetRptAgentFirstCheckInInfoResult> _result = _webApiInfo.GetAgentFirstCheckInInfo(0, "", __agentCodeIn, __fDate, __tDate, "D", "");

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("CheckInDateTime", Convert.ToDateTime(p.wInDateTime).ToString(ConstantString.STR_DATEMINUTE)),
                                            new XElement("CapitalAmount", Math.Round(p.wCapitalAmt ?? 0, 0, MidpointRounding.AwayFromZero)),
                                            new XElement("RollRatio_Cash", p.wRollRatio_C),
                                            new XElement("RollRatio_CIOU", p.wRollRatio_CI),
                                            new XElement("RollRatio_IOU", p.wRollRatio_I),
                                            new XElement("RollRatio_Share", p.wRollRatio_S)
                                            ));
                }
            }
        }

        private void GetCompanyList() {
            List<GetCompanyResult> _result = _webApiInfo.GetCompany(new GetCompanyRt() { pLocation = String.Empty, bPageNum = 1, bPageSize = int.MaxValue, pCName = String.Empty }, ref __errMsg);
            __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("CompNo", p.wCompNo),
                                            new XElement("CompCName", p.wCName)
                                            ));
        }

        private void GetAgentEvaluateRolling() {
            if ((string.IsNullOrEmpty(__agentCodeIn))) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetCRMRollingResult> _result = _webApiInfo.GetCRMRolling(new GetCRMAgentCodeInRt() { pAgentCodeIn = __agentCodeIn }, ref __errMsg); //[spq].[GetCRMRolling] 
                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("currmthRolling", p.wCurrmthRolling),
                                            new XElement("lstThreeMthRolling", p.wLstThreeMthRolling),
                                            new XElement("yearAveRolling", p.wYearAveRolling)
                                            ));
                }
            }
        }

        private void GetAgentEvaluateRollingPeriod() {
            if ((string.IsNullOrEmpty(__agentCodeIn))) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                if (string.IsNullOrEmpty(__fmYearMth) || string.IsNullOrEmpty(__toYearMth)) {
                    __fmYearMth = DateTime.Today.AddYears(-1).AddMonths(1).ToString("yyyyMM");
                    __toYearMth = DateTime.Today.ToString("yyyyMM");
                }

                List<GetCRMRollingPeriodResult> _result =
                    _webApiInfo.GetCRMRollingPeriod(new GetCRMAgentYearRt() { pAgentCodeIn = __agentCodeIn, pFYearMth = __fmYearMth, pTYearMth = __toYearMth }, ref __errMsg);//[spq].[GetCRMRollingPeriod]                 

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("periodAveRolling", p.wPeriodAveRolling),
                                            new XElement("mthlyAvgCreditRollingRatio", (p.wLineRolling) / (p.wCredit == 0 ? 1 : p.wCredit)),
                                            new XElement("lineRolling", p.wLineRolling),
                                            new XElement("soleRolling", p.wSoleRolling),
                                            new XElement("soleRollingOp", p.wSoleRollingOp),
                                            new XElement("soleRollingF", p.wSoleRollingF),
                                            new XElement("soleRollingB", p.wSoleRollingB),
                                            new XElement("subRolling", p.wSubRolling),
                                            new XElement("cashRolling", p.wCashRolling),
                                            new XElement("markerRolling", p.wMarkerRolling),
                                            new XElement("ForeignCageRolling", p.wForeignCageRolling),
                                            new XElement("LiveRolling", p.wLiveRolling),
                                            new XElement("TelRolling", p.wTelRolling),
                                            new XElement("ratioByCash",
                                                new XElement("Cash", p.wCashRolling / ((p.wCashRolling + p.wMarkerRolling) == 0 ? 1 : (p.wCashRolling + p.wMarkerRolling))),
                                                new XElement("NonCash", p.wMarkerRolling / ((p.wCashRolling + p.wMarkerRolling) == 0 ? 1 : (p.wCashRolling + p.wMarkerRolling)))
                                                ),
                                            new XElement("ratioByType",
                                                new XElement("normal", p.wNormalRolling / (p.wSoleRolling == 0 ? 1 : p.wSoleRolling)),
                                                new XElement("operate", p.wOperateRolling / (p.wSoleRolling == 0 ? 1 : p.wSoleRolling)),
                                                new XElement("foreign", p.wForeignRolling / (p.wSoleRolling == 0 ? 1 : p.wSoleRolling)),
                                                new XElement("b", p.wBRolling)
                                                ),
                                            new XElement("ratioBySoleAndSub",
                                                new XElement("sole", p.wSoleRolling / (p.wLineRolling == 0 ? 1 : (p.wLineRolling + p.wLineRolling))),
                                                new XElement("subsidiary", p.wSubRolling / (p.wLineRolling == 0 ? 1 : p.wLineRolling))
                                                ),
                                            new XElement("ratioByOpType",
                                                new XElement("normal", p.wOpNormalRolling / ((p.wOpNormalRolling + p.wOpExterenalRolling + p.wOpOperateRolling) == 0 ? 1 : (p.wOpNormalRolling + p.wOpExterenalRolling + p.wOpOperateRolling))),
                                                new XElement("operate", p.wOpOperateRolling / ((p.wOpNormalRolling + p.wOpExterenalRolling + p.wOpOperateRolling) == 0 ? 1 : (p.wOpNormalRolling + p.wOpExterenalRolling + p.wOpOperateRolling))),
                                                new XElement("externalOp", p.wOpExterenalRolling / ((p.wOpNormalRolling + p.wOpExterenalRolling + p.wOpOperateRolling) == 0 ? 1 : (p.wOpNormalRolling + p.wOpExterenalRolling + p.wOpOperateRolling)))
                                                )
                                            ));
                }
            }
        }

        private void GetAgentEvaluateCommissionPeriod() {
            if ((string.IsNullOrEmpty(__agentCodeIn))) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {

                if (string.IsNullOrEmpty(__yearMth)) {

                    __yearMth = DateTime.Today.ToString("yyyyMM");
                }
                List<GetCRMCommissionResult> _result = _webApiInfo.GetCRMCommission(new GetCRMCommissionRt() { pAgentCodeIn = __agentCodeIn, pYearMth = __yearMth }, ref __errMsg);//[spq].[GetCRMCommission]

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                     new XElement("Code", __errCode),
                                     new XElement("Msg", "Success"),
                                     new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                     new XElement("Count", _result.Count),
                                     from p in _result
                                     select new XElement("Data",
                                             new XElement("compNo", p.wCompNo),

                                             new XElement("commRateC10", p.wCommRateC10),
                                             new XElement("drinkRateC10", p.wDrinkRateC10),
                                             new XElement("commRateI10", p.wCommRateI10),
                                             new XElement("drinkRateI10", p.wDrinkRateI10),
                                             new XElement("commRateCI10", p.wCommRateCI10),
                                             new XElement("drinkRateCI10", p.wDrinkRateCI10),
                                             new XElement("commRateS10", p.wCommRateS10),
                                             new XElement("drinkRateS10", p.wDrinkRateS10),

                                             new XElement("commRateC09", p.wCommRateC09),
                                             new XElement("drinkRateC09", p.wDrinkRateC09),
                                             new XElement("commRateI09", p.wCommRateI09),
                                             new XElement("drinkRateI09", p.wDrinkRateI09),
                                             new XElement("commRateCI09", p.wCommRateCI09),
                                             new XElement("drinkRateCI09", p.wDrinkRateCI09),
                                             new XElement("commRateS09", p.wCommRateS09),
                                             new XElement("drinkRateS09", p.wDrinkRateS09),

                                             new XElement("commRateC08", p.wCommRateC08),
                                             new XElement("drinkRateC08", p.wDrinkRateC08),
                                             new XElement("commRateI08", p.wCommRateI08),
                                             new XElement("drinkRateI08", p.wDrinkRateI08),
                                             new XElement("commRateCI08", p.wCommRateCI08),
                                             new XElement("drinkRateCI08", p.wDrinkRateCI08),
                                             new XElement("commRateS08", p.wCommRateS08),
                                             new XElement("drinkRateS08", p.wDrinkRateS08),

                                             new XElement("commRateC07", p.wCommRateC07),
                                             new XElement("drinkRateC07", p.wDrinkRateC07),
                                             new XElement("commRateI07", p.wCommRateI07),
                                             new XElement("drinkRateI07", p.wDrinkRateI07),
                                             new XElement("commRateCI07", p.wCommRateCI07),
                                             new XElement("drinkRateCI07", p.wDrinkRateCI07),
                                             new XElement("commRateS07", p.wCommRateS07),
                                             new XElement("drinkRateS07", p.wDrinkRateS07),

                                             new XElement("commRateC06", p.wCommRateC06),
                                             new XElement("drinkRateC06", p.wDrinkRateC06),
                                             new XElement("commRateI06", p.wCommRateI06),
                                             new XElement("drinkRateI06", p.wDrinkRateI06),
                                             new XElement("commRateCI06", p.wCommRateCI06),
                                             new XElement("drinkRateCI06", p.wDrinkRateCI06),
                                             new XElement("commRateS06", p.wCommRateS06),
                                             new XElement("drinkRateS06", p.wDrinkRateS06),

                                             new XElement("commRateC05", p.wCommRateC05),
                                             new XElement("drinkRateC05", p.wDrinkRateC05),
                                             new XElement("commRateI05", p.wCommRateI05),
                                             new XElement("drinkRateI05", p.wDrinkRateI05),
                                             new XElement("commRateCI05", p.wCommRateCI05),
                                             new XElement("drinkRateCI05", p.wDrinkRateCI05),
                                             new XElement("commRateS05", p.wCommRateS05),
                                             new XElement("drinkRateS05", p.wDrinkRateS05),

                                             new XElement("commRateC04", p.wCommRateC04),
                                             new XElement("drinkRateC04", p.wDrinkRateC04),
                                             new XElement("commRateI04", p.wCommRateI04),
                                             new XElement("drinkRateI04", p.wDrinkRateI04),
                                             new XElement("commRateCI04", p.wCommRateCI04),
                                             new XElement("drinkRateCI04", p.wDrinkRateCI04),
                                             new XElement("commRateS04", p.wCommRateS04),
                                             new XElement("drinkRateS04", p.wDrinkRateS04),

                                             new XElement("commRateC03", p.wCommRateC03),
                                             new XElement("drinkRateC03", p.wDrinkRateC03),
                                             new XElement("commRateI03", p.wCommRateI03),
                                             new XElement("drinkRateI03", p.wDrinkRateI03),
                                             new XElement("commRateCI03", p.wCommRateCI03),
                                             new XElement("drinkRateCI03", p.wDrinkRateCI03),
                                             new XElement("commRateS03", p.wCommRateS03),
                                             new XElement("drinkRateS03", p.wDrinkRateS03),

                                             new XElement("commRateC02", p.wCommRateC02),
                                             new XElement("drinkRateC02", p.wDrinkRateC02),
                                             new XElement("commRateI02", p.wCommRateI02),
                                             new XElement("drinkRateI02", p.wDrinkRateI02),
                                             new XElement("commRateCI02", p.wCommRateCI02),
                                             new XElement("drinkRateCI02", p.wDrinkRateCI02),
                                             new XElement("commRateS02", p.wCommRateS02),
                                             new XElement("drinkRateS02", p.wDrinkRateS02),

                                             new XElement("commRateC01", p.wCommRateC01),
                                             new XElement("drinkRateC01", p.wDrinkRateC01),
                                             new XElement("commRateI01", p.wCommRateI01),
                                             new XElement("drinkRateI01", p.wDrinkRateI01),
                                             new XElement("commRateCI01", p.wCommRateCI01),
                                             new XElement("drinkRateCI01", p.wDrinkRateCI01),
                                             new XElement("commRateS01", p.wCommRateS01),
                                             new XElement("drinkRateS01", p.wDrinkRateS01)
                                             ));
                }
            }
        }

        private void GetAgentEvaluateExpensePeriod() {
            if ((string.IsNullOrEmpty(__agentCodeIn))) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                if (string.IsNullOrEmpty(__fmYearMth) || string.IsNullOrEmpty(__toYearMth)) {
                    __fmYearMth = DateTime.Today.AddYears(-1).AddMonths(1).ToString("yyyyMM");
                    __toYearMth = DateTime.Today.ToString("yyyyMM");
                }
                List<GetCRMExpensePeriodResult> _result =
                    _webApiInfo.GetCRMExpensePeriod(new GetCRMAgentYearRt() { pAgentCodeIn = __agentCodeIn, pFYearMth = __fmYearMth, pTYearMth = __toYearMth }, ref __errMsg);//[spq].[GetCRMExpensePeriod] 

                if (__errCode == 0) {
                    if (_result.Count() > 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("inExpenseRatio", p.wCardAmountInt / (p.wCardAmountInt + p.wCardAmountExt)),
                                                new XElement("exExpenseRatio", p.wCardAmountExt / (p.wCardAmountInt + p.wCardAmountExt))
                                                ));
                    } else {
                        __responseXml = new XElement("result",
                                 new XElement("Code", __errCode),
                                 new XElement("Msg", "Success"),
                                 new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                 new XElement("Count", _result.Count),
                                 from p in _result
                                 select new XElement("Data",
                                         new XElement("inExpenseRatio", 0),
                                         new XElement("exExpenseRatio", 0)
                                         ));
                    }
                }
            }
        }

        private void GetAgentEvaluateSavingPeriod() {
            if ((string.IsNullOrEmpty(__agentCodeIn))) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                if (string.IsNullOrEmpty(__fmYearMth) || string.IsNullOrEmpty(__toYearMth)) {
                    __fmYearMth = DateTime.Today.AddYears(-1).AddMonths(1).ToString("yyyyMM");
                    __toYearMth = DateTime.Today.ToString("yyyyMM");
                }
                List<GetCRMSavingPeriodResult> _result =
                    _webApiInfo.GetCRMSavingPeriod(new GetCRMAgentYearRt() { pAgentCodeIn = __agentCodeIn, pFYearMth = __fmYearMth, pTYearMth = __toYearMth }, ref __errMsg);//[spq].[GetCRMSavingPeriod]

                if (__errCode == 0) {

                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("savingAmt", p.wSaving),
                                            new XElement("mthIntSavingAmt", p.wMthSavingAmt),
                                            new XElement("avgSavingAmt", p.wAvgSavingAmt),
                                            new XElement("tranCount", p.wTranCount),
                                            new XElement("avgTransferCountIn", p.wAvgTransferCountIn),
                                            new XElement("avgTransferCountOut", p.wAvgTransferCountOut)
                                            ));
                }
            }
        }

        private void GetAgentEvaluateMarkerHistoryPeriod() {
            if ((string.IsNullOrEmpty(__agentCodeIn))) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                if (string.IsNullOrEmpty(__fmYearMth) || string.IsNullOrEmpty(__toYearMth)) {
                    __fmYearMth = DateTime.Today.AddYears(-1).AddMonths(1).ToString("yyyyMM"); ;
                    __toYearMth = DateTime.Today.ToString("yyyyMM");
                }
                List<GetCRMMarkerHistoryResult> _result =
                    _webApiInfo.GetCRMMarkerHistory(new GetCRMAgentYearRt() { pAgentCodeIn = __agentCodeIn, pFYearMth = __fmYearMth, pTYearMth = __toYearMth }, ref __errMsg);//[spq].[GetCRMMarkerHistory]

                if (__errCode == 0) {

                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("refNo", p.wRefNo),
                                            new XElement("ioutype", p.wIOUType == "IOU" ? Lang.global_txtSpecialIOULoan : p.wIOUType == "CH" ? Lang.global_optCashType_CH : p.wIOUType == "F" ? Lang.global_optCashType_F : Lang.global_optCashType_O),
                                            new XElement("rtnType", p.wReturnType == "M" ? Lang.txtMarkerReturnTypeM : p.wReturnType == "C" ? Lang.txtMarkerReturnTypeC : p.wReturnType == "R" ? Lang.txtMarkerReturnTypeR : Lang.txtMarkerReturnTypeW),
                                            new XElement("rtnAmt", p.wAmountHKD),
                                            new XElement("rtnDate", p.wRtnDate)
                                            ));
                }
            }
        }

        private void GetAgentEvaluateLikeAccount() {
            if ((string.IsNullOrEmpty(__agentCodeIn))) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetCRMLikeAccountResult> _result = _webApiInfo.GetCRMLikeAccount(new GetCRMAgentCodeInRt() { pAgentCodeIn = __agentCodeIn }, ref __errMsg); //[spq].[GetCRMLikeAccount] 

                if (__errCode == 0) {

                    __responseXml = new XElement("result",
                                      new XElement("Code", __errCode),
                                      new XElement("Msg", "Success"),
                                      new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                      new XElement("Count", _result.Count),
                                      from p in _result
                                      select new XElement("Data",
                                              new XElement("agentCode_Display", p.wAgentCode_Display),
                                              new XElement("agentName", p.wCName),
                                              new XElement("IDNo", p.wIDNo),
                                              new XElement("telNo", p.wTel),
                                              new XElement("creditAmt", p.wCreditAmt),
                                              new XElement("cashLoanAmt", p.wCashLoanAmt),
                                              new XElement("capitalAmt", p.wCapitalAmt),
                                              new XElement("creditCapitalAmt", p.wCreditCapitalAmt),
                                              new XElement("mthInterestAmt", p.wMthInterestAmt),
                                              new XElement("masterCasinoCreditAmt", p.wMasterCasinoCreditAmt),
                                              new XElement("creditAmtYellow", p.wCreditAmtYellow),
                                              new XElement("creditAmtForeign", p.wCreditAmtForeign)
                                              ));
                }
            }
        }

        private void GetAgentEvaluateOperateorForeign() {
            if ((string.IsNullOrEmpty(__agentCodeIn) || string.IsNullOrEmpty(__type))) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                if (string.IsNullOrEmpty(__fmYearMth) || string.IsNullOrEmpty(__toYearMth)) {
                    __fmYearMth = DateTime.Today.AddYears(-1).AddMonths(1).ToString("yyyyMM"); ;
                    __toYearMth = DateTime.Today.ToString("yyyyMM");
                }

                List<GetCRMOperateOrForeignPeriodResult> _result = new List<GetCRMOperateOrForeignPeriodResult>();
                _result = _webApiInfo.GetCRMOperateOrForeignPeriod(
                                  new GetCRMOperateOrForeignPeriodRt() { pAgentCodeIn = __agentCodeIn, pFYearMth = __fmYearMth, pTYearMth = __toYearMth, pType = __type }, ref __errMsg);//[spq].[GetCRMOperateOrForeignPeriod]

                #region 已轉移至WebApiInfo.GetCRMOperateOrForeignPeriod方法中
                //bool _isOperateNewDbFlow = false;
                //_isOperateNewDbFlow = _webApiInfo.GetIsOperateNewDbFlow(ref __errMsg);
                ////營運，並且是用New Db Flow(Operate table 在Rollsmary_Operate)
                //if (__type == "Y" && _isOperateNewDbFlow) {

                //    List<GetSettlePeriod_ByYearMth_WebApiResult> _spList = _webApiInfo.GetSettlePeriod_ByYearMth_WebApi(
                //        new GetSettlePeriod_ByYearMth_WebApiRt() { pFYearMth = __fmYearMth, pTYearMth = __toYearMth }, ref __errMsg);
                //    OperateDbSoapClient _client = new OperateDbSoapClient();
                //    List<OPDB_GetCRMOperateOrForeignPeriod_ByAgentCodeInResult> _opList = _client.OPDB_GetCRMOperateOrForeignPeriod_ByAgentCodeIn(new OPDB_GetCRMOperateOrForeignCountPeriod_ByAgentCodeInRt() { pAgentCodeIn = __agentCodeIn }, ref __errMsg).ToList();

                //    _result.AddRange(_opList.Where(s => _spList.Where(p => p.wPeriodCodeIn.Trim() == s.wPeriodCodeIn.Trim()).Count() > 0).Select(s => s.CastWithPropertyNames<GetCRMOperateOrForeignPeriodResult>()).ToList());


                //} else {
                //    //不是Db flow(Operate table在Rollsmary)


                //} 
                #endregion

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                      new XElement("Code", __errCode),
                                      new XElement("Msg", "Success"),
                                      new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                      new XElement("Count", _result.Count),
                                      from p in _result
                                      select new XElement("Data",
                                              new XElement("date", p.wCurDateTime.ToString(ConstantString.STR_DATETIME)),
                                              new XElement("refNo", p.wRefNo),
                                              new XElement("capitalAmt", p.wCapital),
                                              new XElement("rollingAmt", p.wRolling),
                                              new XElement("winlossAmt", p.wWinLoss),
                                              new XElement("expenseAmt", p.wExpense)
                                        ));
                }
            }
        }

        private void GetAgentEvaluateMarker() {
            if ((string.IsNullOrEmpty(__agentCodeIn))) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetCRMMarkerResult> _result = _webApiInfo.GetCRMMarker(new GetCRMAgentCodeInRt() { pAgentCodeIn = __agentCodeIn }, ref __errMsg);//[spq].[GetCRMMarker]

                if (__errCode == 0) {

                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("outstandingAmt", p.wOutStanding),
                                            new XElement("expireOutstandingAmt", p.wExpireOutStanding),
                                            new XElement("lstOverDueDay", p.wLstOverDueDay),
                                            new XElement("lstOverDueDayAmt", p.wLstOverDueDayAmt),
                                            new XElement("outstandingCAmt", p.wCHOutstanding),
                                            new XElement("expireOutstandingCAmt", p.wCHExpireOutstanding),
                                            new XElement("lstCOverDueDay", p.wCHLstOverDueDay),
                                            new XElement("lstCOverDueDayAmt", p.wCHLstOverDueDayAmt),
                                            new XElement("outstandingFAmt", p.wFOutstanding),
                                            new XElement("expireOutstandingFAmt", p.wFExpireOutstanding),
                                            new XElement("lstFOverDueDay", p.wFLstOverDueDay),
                                            new XElement("lstFOverDueDayAmt", p.wFLstOverDueDayAmt),
                                            new XElement("outstandingYAmt", p.wYOutstanding),
                                            new XElement("expireOutstandingYAmt", p.wYExpireOutstanding),
                                            new XElement("lstYOverDueDay", p.wYLstOverDueDay),
                                            new XElement("lstYOverDueDayAmt", p.wYLstOverDueDayAmt),
                                            new XElement("returnMethod", p.wPaymentMethod),
                                            new XElement("onTimeReturnCnt", p.wOutTtlStandingCount - p.wExpireOutStandingCount),
                                            new XElement("overdueReturnCnt", p.wExpireOutStandingCount),
                                            new XElement("ratioByOut",
                                                new XElement("nonExpire", (p.wOutTtlStandingCount - p.wExpireOutStandingCount) / (p.wOutTtlStandingCount == 0 ? 1 : p.wOutTtlStandingCount)),
                                                new XElement("expire", (p.wExpireOutStandingCount) / (p.wOutTtlStandingCount == 0 ? 1 : p.wOutTtlStandingCount))
                                                ),
                                            new XElement("ratioByOutAmt",
                                                new XElement("nonExpireAmt", (p.wTtlOutStandingAmt - p.wTtlExpireOutStandingAmt) / (p.wTtlOutStandingAmt == 0 ? 1 : p.wTtlOutStandingAmt)),
                                                new XElement("expireAmt", (p.wTtlExpireOutStandingAmt) / (p.wTtlOutStandingAmt == 0 ? 1 : p.wTtlOutStandingAmt))
                                                ),
                                            new XElement("ratioByRtn",
                                                new XElement("rtn", (p.wRtnTtlCount - p.wRtnExpireCount) / (p.wRtnTtlCount == 0 ? 1 : p.wRtnTtlCount)),
                                                new XElement("expireRtn", (p.wRtnExpireCount) / (p.wRtnTtlCount == 0 ? 1 : p.wRtnTtlCount))
                                                ),
                                             new XElement("rationbyRtnAmt",
                                                new XElement("rtnAmt", (p.wRtnTtlAmt - p.wRtnExpireAmt) / (p.wRtnTtlAmt == 0 ? 1 : p.wRtnTtlAmt)),
                                                new XElement("expireRtnAmt", (p.wRtnExpireAmt) / (p.wRtnTtlAmt == 0 ? 1 : p.wRtnTtlAmt))
                                                ),
                                             new XElement("ttlAmt", p.wTtlAmt),
                                             new XElement("maxLstOverDueDay", p.wMaxLstOverDueDay),
                                             new XElement("outTtlStandingCount", p.wOutTtlStandingCount),
                                             new XElement("expireOutStandingCount", p.wExpireOutStandingCount),
                                             new XElement("rtnExpireAmt", p.wTtlExpireRtnAmt),
                                             new XElement("rtnAmt", p.wTtlOnTimeRtnAmt),
                                             new XElement("expireOutstandingAmt30Day", p.wExpireOutstanding30Day),
                                             new XElement("ttlExpireOutstandingAmt30Day", p.wTtlExpireOutstanding30Day),
                                             new XElement("avgReturnDay", p.wReturnDay / (p.wReturnCount == 0 ? 1 : p.wReturnCount))
                                            ));
                }
            }
        }

        private void GetMarketingAgentSummary() {
            if ((string.IsNullOrEmpty(__agentCodeIn))) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetCRMMarketingAgentSummaryResult> _result = _webApiInfo.GetCRMMarketingAgentSummary(new GetCRMMarketingAgentSummaryRt() { pAgentCodeIns = __agentCodeIn }, ref __errMsg);//[spq].[GetCRMMarketingAgentSummary]

                if (__errCode == 0) {

                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("agentCodeIn", p.wAgentCodeIn),
                                            new XElement("checkInCapitalPast3MonthMax", p.wCheckInCapitalPast3MonthMax),
                                            new XElement("checkInCapitalPast2MonthMax", p.wCheckInCapitalPast2MonthMax),
                                            new XElement("checkInCapitalLastMonthMax", p.wCheckInCapitalLastMonthMax),
                                            new XElement("checkInCapitalThisMonthMax", p.wCheckInCapitalThisMonthMax),
                                            new XElement("checkInCapitalPast3MonthAvg", p.wCheckInCapitalPast3MonthTtl / (p.wCheckInCountPast3Month == 0 ? 1 : p.wCheckInCountPast3Month)),
                                            new XElement("checkInCapitalPast2MonthAvg", p.wCheckInCapitalPast2MonthTtl / (p.wCheckInCountPast2Month == 0 ? 1 : p.wCheckInCountPast2Month)),
                                            new XElement("checkInCapitalLastMonthAvg", p.wCheckInCapitalLastMonthTtl / (p.wCheckInCountLastMonth == 0 ? 1 : p.wCheckInCountLastMonth)),
                                            new XElement("checkInCapitalThisMonthAvg", p.wCheckInCapitalThisMonthTtl / (p.wCheckInCountThisMonth == 0 ? 1 : p.wCheckInCountThisMonth)),
                                            new XElement("checkInCountPast3Month", p.wCheckInCountPast3Month),
                                            new XElement("checkInCountPast2Month", p.wCheckInCountPast2Month),
                                            new XElement("checkInCountLastMonth", p.wCheckInCountLastMonth),
                                            new XElement("checkInCountThisMonth", p.wCheckInCountThisMonth),
                                            new XElement("lastCheckInDate", (string.IsNullOrEmpty(p.wLastCheckInDate.ToString()) ? "" : p.wLastCheckInDate.Value.ToString(ConstantString.STR_DATE))),
                                            new XElement("monthlyInterest", p.wMonthlyInterest),
                                            new XElement("capital", p.wCapital),
                                            new XElement("credit", p.wCredit),
                                            new XElement("uCredit", p.wUCredit),
                                            new XElement("operateCredit", p.wOperateCredit),
                                            new XElement("foreignCredit", p.wForeignCredit),
                                            new XElement("freezeCredit", p.wFreezeCredit),
                                            new XElement("bookChip", p.wBookChip),
                                            new XElement("totalOverdueIOU", p.wTotalOverdueIOU),
                                            new XElement("maxOverdueDay", p.wMaxOverdueDay),
                                            new XElement("rollingPast3Month", p.wRollingPast3Month),
                                            new XElement("winlossPast3Month", p.wWinlossPast3Month),
                                            new XElement("rollingPast2Month", p.wRollingPast2Month),
                                            new XElement("winlossPast2Month", p.wWinlossPast2Month),
                                            new XElement("rollingLastMonth", p.wRollingLastMonth),
                                            new XElement("winlossLastMonth", p.wWinlossLastMonth),
                                            new XElement("rollingThisMonth", p.wRollingThisMonth),
                                            new XElement("winlossThisMonth", p.wWinlossThisMonth)
                                            ));
                }
            }
        }

        private void GetMarketingAgentRolling() {
            if (__fDate == DateTime.MinValue || __tDate == DateTime.MinValue) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetCRMMarketingAgentResult> _result = _webApiInfo.GetCRMMarketingAgent(
                    new GetCRMMarketingAgentRt() {
                        pName = "Rolling",
                        pMatchTarget = __matchTarget,
                        pMoreThan = __moreThan,
                        pLessThan = __lessThan,
                        pCondition = null,
                        pFromDate = __fDate,
                        pToDate = __tDate,
                        pShowSubLevel = __isChildAgentIncluded
                    }, ref __errMsg);//[spq].[GetCRMMarketingAgent]                

                if (__errCode == 0) {

                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("agentCodeIn", p.wAgentCodeIn)
                                            ));
                }
            }
        }

        private void GetMarketingAgentCredit() {
            List<GetCRMMarketingAgentResult> _result = _webApiInfo.GetCRMMarketingAgent(
                    new GetCRMMarketingAgentRt() {
                        pName = "Credit",
                        pMatchTarget = __matchTarget,
                        pMoreThan = __moreThan,
                        pLessThan = __lessThan,
                        pCondition = __condition,
                        pFromDate = null,
                        pToDate = null,
                        pShowSubLevel = null
                    }, ref __errMsg);//[spq].[GetCRMMarketingAgent]

            if (__errCode == 0) {

                __responseXml = new XElement("result",
                                new XElement("Code", __errCode),
                                new XElement("Msg", "Success"),
                                new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                new XElement("Count", _result.Count),
                                from p in _result
                                select new XElement("Data",
                                        new XElement("agentCodeIn", p.wAgentCodeIn)
                                        ));
            }
        }

        private void GetMarketingAgentMonthlyInterest() {
            List<GetCRMMarketingAgentResult> _result = _webApiInfo.GetCRMMarketingAgent(
                    new GetCRMMarketingAgentRt() {
                        pName = "MonthlyInterest",
                        pMatchTarget = __matchTarget,
                        pMoreThan = __moreThan,
                        pLessThan = __lessThan,
                        pCondition = __condition,
                        pFromDate = null,
                        pToDate = null,
                        pShowSubLevel = null
                    }, ref __errMsg);//[spq].[GetCRMMarketingAgent]

            if (__errCode == 0) {

                __responseXml = new XElement("result",
                                new XElement("Code", __errCode),
                                new XElement("Msg", "Success"),
                                new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                new XElement("Count", _result.Count),
                                from p in _result
                                select new XElement("Data",
                                        new XElement("agentCodeIn", p.wAgentCodeIn)
                                        ));
            }
        }

        private void GetMarketingAgentByWinLoss() {
            if (__fDate == DateTime.MinValue || __tDate == DateTime.MinValue) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetCRMMarketingAgentResult> _result = _webApiInfo.GetCRMMarketingAgent(
                    new GetCRMMarketingAgentRt() {
                        pName = "WinLoss",
                        pMatchTarget = "Y",
                        pMoreThan = __moreThan,
                        pLessThan = __lessThan,
                        pCondition = null,
                        pFromDate = __fDate,
                        pToDate = __tDate,
                        pShowSubLevel = null
                    }, ref __errMsg);//[spq].[GetCRMMarketingAgent]

                if (__errCode == 0) {

                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("agentCodeIn", p.wAgentCodeIn)
                                            ));
                }
            }
        }

        private void GetMarketingAgentByCapital() {
            if (__fDate == DateTime.MinValue || __tDate == DateTime.MinValue) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetCRMMarketingAgentResult> _result = _webApiInfo.GetCRMMarketingAgent(
                    new GetCRMMarketingAgentRt() {
                        pName = "Capital",
                        pMatchTarget = "Y",
                        pMoreThan = __moreThan,
                        pLessThan = __lessThan,
                        pCondition = null,
                        pFromDate = __fDate,
                        pToDate = __tDate,
                        pShowSubLevel = null
                    }, ref __errMsg);//[spq].[GetCRMMarketingAgent]                

                if (__errCode == 0) {

                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("agentCodeIn", p.wAgentCodeIn)
                                            ));
                }
            }
        }

        private void GetAgentEvaluatePaymentMethodHistory() {
            if ((string.IsNullOrEmpty(__agentCodeIn))) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                if (string.IsNullOrEmpty(__fmYearMth) || string.IsNullOrEmpty(__toYearMth)) {
                    __fmYearMth = DateTime.Today.AddYears(-1).AddMonths(1).ToString("yyyyMM"); ;
                    __toYearMth = DateTime.Today.ToString("yyyyMM");
                }

                __fDate = DateTime.ParseExact(__fmYearMth + "01", "yyyyMMdd", null, DateTimeStyles.None);
                __tDate = DateTime.ParseExact(__toYearMth + "01", "yyyyMMdd", null, DateTimeStyles.None);
                __tDate = __tDate.AddMonths(1).AddDays(-1);
                List<GetCRMPayMethodHistoryResult> _result
                    = _webApiInfo.GetCRMPayMethodHistory(new GetCRMPayMethodHistoryRt() { pAgentCodeIn = __agentCodeIn, pFDate = __fDate, pTDate = __tDate }, ref __errMsg);

                if (__errCode == 0) {

                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                   from p in _result
                                   select new XElement("Data",
                                           new XElement("createDate", p.wCurDateTime),
                                           new XElement("paymentMethod", p.wPaymentMethod)
                                           ));
                }
            }
        }

        //轉碼不達標 (舊)
        private void GetSubstandardVIPRollingAgent() {
            if (string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("GetSubstandardVIPRollingAgent", 0, null, null, null, __yearMth, "", "", 0, 0);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("AgentCode", p.wAgentCode),
                                                new XElement("AgentName", p.wAgentCName),
                                                new XElement("AgentTelNo", p.wTel),
                                                new XElement("AgentLevelType", p.wAccountType),
                                                new XElement("AgentType", p.wAgentType),
                                                new XElement("LevelType", p.wLevelType),
                                                new XElement("CapitalStock", p.wCapitalAmt),
                                                new XElement("MonthlyInterest", p.wMthInterestAmt),
                                                new XElement("CasinoCreditAmount", p.wMasterCasinoCreditAmt),
                                                new XElement("CreditAmount", p.wCreditAmt),
                                                new XElement("CompanyCreditAmount", p.wCreditCapitalAmt),
                                                new XElement("CashCredit", p.wCashLoanAmt),
                                                new XElement("FreezeAmount", p.wFreezeAmt),
                                                new XElement("RollingPast3Months", p.wRollingPast3Month),
                                                new XElement("RollingThisMonth", p.wRollingThisMonth),
                                                new XElement("WinLoss", p.wWinLoss),
                                                new XElement("CompanyWinLossRatio", p.wCompWinLossRatio),
                                                //new XElement("AgentRelation", ""),
                                                //new XElement("CageRelation", ""),
                                                //new XElement("CageCredit", ""),
                                                new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                                new XElement("FollowMktAssissant", p.wFollowMktAssistant),
                                                //new XElement("FollowStatus", ""),
                                                //new XElement("SubStandardSoon", ""),
                                                new XElement("Remark", p.wRemark)
                                                ));
                    }
                }
            }
        }

        // 月息出碼無批額 (舊)
        private void GetAgentHasRollingNoCredit() {
            if (__fDate == DateTime.MinValue || __tDate == DateTime.MinValue) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("GetAgentHasRollingNoCredit", 0, null, __fDate, __tDate, "", "", "", 0, 0);

                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("AgentCode", p.wAgentCode),
                                                new XElement("AgentName", p.wAgentCName),
                                                new XElement("AgentTelNo", p.wTel),
                                                new XElement("LineGroup", p.wLineGrp),
                                                new XElement("AgentType", p.wAgentType),
                                                new XElement("LevelType", p.wLevelType),
                                                new XElement("MonthlyInterest", p.wMthInterestAmt),
                                                new XElement("CashCredit", p.wCashLoanAmt),
                                                new XElement("RollingPast3Months", p.wRollingPast3Month),
                                                new XElement("RollingThisMonth", p.wRollingThisMonth),
                                                new XElement("CheckInCapital", p.wCapitalCheckIn),
                                                new XElement("CheckInCount", p.wCheckInCnt),
                                                new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                                new XElement("FollowMktAssissant", p.wFollowMktAssistant),
                                                new XElement("Remark", p.wRemark)
                                                //new XElement("Potential", ""),
                                                //new XElement("CreditWillingness", ""),
                                                //new XElement("FollowStatus", "")
                                                ));
                    }
                }
            }
        }

        // 非VIP連續三個月轉碼 (舊)
        private void GetAgentRolling3Months() {
            if (string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("GetAgentRolling3Months", 0, null, null, null, __yearMth, "", "", 0, 0);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("AgentCode", p.wAgentCode),
                                                new XElement("AgentName", p.wAgentCName),
                                                new XElement("AgentTelNo", p.wTel),
                                                new XElement("LineGroup", p.wLineGrp),
                                                new XElement("AgentType", p.wAgentType),
                                                new XElement("LevelType", p.wLevelType),
                                                new XElement("MonthlyInterest", p.wMthInterestAmt),
                                                new XElement("CasinoCreditAmount", p.wMasterCasinoCreditAmt),
                                                new XElement("CreditAmount", p.wCreditAmt),
                                                new XElement("CompanyCreditAmount", p.wCreditCapitalAmt),
                                                new XElement("CashCredit", p.wCashLoanAmt),
                                                new XElement("FreezeAmount", p.wFreezeAmt),
                                                new XElement("RollingPast3Months", p.wRollingPast3Month),
                                                new XElement("RollingThisMonth", p.wRollingThisMonth),
                                                new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                                new XElement("FollowMktAssissant", p.wFollowMktAssistant),
                                                //new XElement("FollowStatus", ""),
                                                new XElement("Remark", p.wRemark)
                                                ));
                    }
                }
            }
        }

        // 活躍戶口 (舊)
        private void GetMonthlyActiveAgent() {
            if (string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("GetMonthlyActiveAgent", 0, null, null, null, __yearMth, "", "", 0, 0);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("AgentCode", p.wAgentCode),
                                                new XElement("AgentName", p.wAgentCName),
                                                new XElement("AgentTelNo", p.wTel),
                                                new XElement("LineGroup", p.wLineGrp),
                                                new XElement("AgentType", p.wAgentType),
                                                new XElement("LevelType", p.wLevelType),
                                                new XElement("CapitalStock", p.wCapitalAmt),
                                                new XElement("MonthlyInterest", p.wMthInterestAmt),
                                                new XElement("CasinoCreditAmount", p.wMasterCasinoCreditAmt),
                                                new XElement("CreditAmount", p.wCreditAmt),
                                                new XElement("CompanyCreditAmount", p.wCreditCapitalAmt),
                                                new XElement("CashCredit", p.wCashLoanAmt),
                                                new XElement("FreezeAmount", p.wFreezeAmt),
                                                new XElement("RollingPast3Months", p.wRollingPast3Month),
                                                new XElement("RollingThisMonth", p.wRollingThisMonth),
                                                new XElement("AverageGameTime", p.wGameTime),
                                                new XElement("CheckInCapital", p.wCapitalCheckIn),
                                                new XElement("CheckInCount", p.wCheckInCnt),
                                                new XElement("TopCheckInCapital", p.wCapitalMax),
                                                new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                                new XElement("FollowMktAssissant", p.wFollowMktAssistant),
                                                //new XElement("FollowStatus", ""),
                                                new XElement("Remark", p.wRemark)
                                                ));
                    }
                }
            }
        }

        // 輸贏排名 (舊)
        private void GetAgentWinLossTop20() {
            if (__fDate == DateTime.MinValue || __tDate == DateTime.MinValue) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("GetAgentWinLossTop20", 0, null, __fDate, __tDate, "", "", "", 0, 0);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                 new XElement("AgentCode", p.wAgentCode),
                                                 new XElement("AgentName", p.wAgentCName),
                                                 new XElement("AgentTelNo", p.wTel),
                                                 new XElement("LineGroup", p.wLineGrp),
                                                 new XElement("AgentType", p.wAgentType),
                                                 new XElement("LevelType", p.wLevelType),
                                                 new XElement("CapitalStock", p.wCapitalAmt),
                                                 new XElement("MonthlyInterest", p.wMthInterestAmt),
                                                 new XElement("CasinoCreditAmount", p.wMasterCasinoCreditAmt),
                                                 new XElement("CreditAmount", p.wCreditAmt),
                                                 new XElement("CompanyCreditAmount", p.wCreditCapitalAmt),
                                                 new XElement("CashCredit", p.wCashLoanAmt),
                                                 new XElement("FreezeAmount", p.wFreezeAmt),
                                                 new XElement("RollingPast3Months", p.wRollingPast3Month),
                                                 new XElement("RollingThisMonth", p.wRollingThisMonth),
                                                 new XElement("AverageGameTime", p.wGameTime),
                                                 new XElement("WinLoss", p.wWinLoss),
                                                 new XElement("CompanyWinLossRatio", p.wCompWinLossRatio)
                                                 ));
                    }
                }
            }
        }

        // 大額入場無批額名單 (舊)
        private void GetAgentHighCapitalNoCredit() {
            if (__fDate == DateTime.MinValue || __tDate == DateTime.MinValue) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("GetAgentHighCapitalNoCredit", 0, null, __fDate, __tDate, "", "", "", 0, 0);

                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                 new XElement("AgentCode", p.wAgentCode),
                                                 new XElement("AgentName", p.wAgentCName),
                                                 new XElement("AgentTelNo", p.wTel),
                                                 new XElement("LineGroup", p.wLineGrp),
                                                 new XElement("AgentType", p.wAgentType),
                                                 new XElement("LevelType", p.wLevelType),
                                                 new XElement("MonthlyInterest", p.wMthInterestAmt),
                                                 new XElement("CashCredit", p.wCashLoanAmt),
                                                 new XElement("RollingPast3Months", p.wRollingPast3Month),
                                                 new XElement("RollingThisMonth", p.wRollingThisMonth),
                                                 new XElement("CheckInCapital", p.wCapitalCheckIn),
                                                 new XElement("CheckInCount", p.wCheckInCnt),
                                                 new XElement("TopCheckInCapital", p.wCapitalMax),
                                                 new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                                 new XElement("FollowMktAssissant", p.wFollowMktAssistant),
                                                 new XElement("Remark", p.wRemark)
                                                 ));
                    }
                }
            }
        }

        // 有批額超過1個月無買碼入場名單 (舊)
        private void GetSubstandardAgentCreditOver1M() {
            if (string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("GetSubstandardAgentCreditOver1M", 0, null, null, null, __yearMth, "", "", 0, 0);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("AgentCode", p.wAgentCode),
                                                new XElement("AgentName", p.wAgentCName),
                                                new XElement("AgentTelNo", p.wTel),
                                                new XElement("LineGroup", p.wLineGrp),
                                                new XElement("AgentType", p.wAgentType),
                                                new XElement("LevelType", p.wLevelType),
                                                new XElement("CapitalStock", p.wCapitalAmt),
                                                new XElement("MonthlyInterest", p.wMthInterestAmt),
                                                new XElement("CasinoCreditAmount", p.wMasterCasinoCreditAmt),
                                                new XElement("CreditAmount", p.wCreditAmt),
                                                new XElement("CompanyCreditAmount", p.wCreditCapitalAmt),
                                                new XElement("CashCredit", p.wCashLoanAmt),
                                                new XElement("FreezeAmount", p.wFreezeAmt),
                                                new XElement("RollingPast3Months", p.wRollingPast3Month),
                                                new XElement("RollingThisMonth", p.wRollingThisMonth),
                                                new XElement("TopCheckInCapital", p.wCapitalMax),
                                                //new XElement("AgentRelation", ""),
                                                //new XElement("CageRelation", ""),
                                                //new XElement("CageCredit", ""),
                                                new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                                new XElement("FollowMktAssissant", p.wFollowMktAssistant)
                                                //new XElement("FollowStatus", ""),
                                                //new XElement("OverDue", "")
                                                ));
                    }
                }
            }
        }

        //批額1千不達標 (舊)
        private void GetAgentCreditOver100KRollUnder1M() {
            if (string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("GetAgentCreditOver100KRollUnder1M", 0, null, null, null, __yearMth, "", "", 0, 0);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                               new XElement("AgentCode", p.wAgentCode),
                                               new XElement("AgentName", p.wAgentCName),
                                               new XElement("AgentTelNo", p.wTel),
                                               new XElement("LineGroup", p.wLineGrp),
                                               new XElement("AgentType", p.wAgentType),
                                               new XElement("LevelType", p.wLevelType),
                                               new XElement("CapitalStock", p.wCapitalAmt),
                                               new XElement("MonthlyInterest", p.wMthInterestAmt),
                                               new XElement("CasinoCreditAmount", p.wMasterCasinoCreditAmt),
                                               new XElement("CreditAmount", p.wCreditAmt),
                                               new XElement("CompanyCreditAmount", p.wCreditCapitalAmt),
                                               new XElement("CashCredit", p.wCashLoanAmt),
                                               new XElement("FreezeAmount", p.wFreezeAmt),
                                               new XElement("RollingPast3Months", p.wRollingPast3Month),
                                               new XElement("RollingThisMonth", p.wRollingThisMonth),
                                               new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                               new XElement("FollowMktAssissant", p.wFollowMktAssistant),
                                               new XElement("MaxOverDueDay", p.wMaxOverdueDay),
                                               new XElement("TotalOverDueAmount", p.wTotOverdueAmt)
                                               ));
                    }
                }
            }
        }

        // 無批額轉碼過億 (舊)
        private void GetAgentRollingOver10MNoCredit() {
            if (string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("GetAgentRollingOver10MNoCredit", 0, null, null, null, __yearMth, "", "", 0, 0);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                               new XElement("AgentCode", p.wAgentCode),
                                               new XElement("AgentName", p.wAgentCName),
                                               new XElement("AgentTelNo", p.wTel),
                                               new XElement("AgentLevelType", p.wAccountType),
                                               new XElement("AgentType", p.wAgentType),
                                               new XElement("LevelType", p.wLevelType),
                                               new XElement("CapitalStock", p.wCapitalAmt),
                                               new XElement("MonthlyInterest", p.wMthInterestAmt),
                                               new XElement("CasinoCreditAmount", p.wMasterCasinoCreditAmt),
                                               new XElement("CreditAmount", p.wCreditAmt),
                                               new XElement("CompanyCreditAmount", p.wCreditCapitalAmt),
                                               new XElement("CashCredit", p.wCashLoanAmt),
                                               new XElement("FreezeAmount", p.wFreezeAmt),
                                               new XElement("RollingPast3Months", p.wRollingPast3Month),
                                               new XElement("RollingThisMonth", p.wRollingThisMonth),
                                               //new XElement("AgentRelation", ""),
                                               new XElement("UpLevelAgentInfo", p.wUpLvlAgentCName),
                                               new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                                new XElement("FollowMktAssissant", p.wFollowMktAssistant),
                                               //new XElement("FollowStatus", ""),
                                               new XElement("Remark", p.wRemark)

                                               ));
                    }
                }
            }
        }

        // 每週新開戶口 (舊)
        private void GetNewAgentRollingRanking() {
            if (__fDate == null || __tDate == null) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("GetNewAgentRollingRanking", 0, null, __fDate, __tDate, "", "", "", 0, 0);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                               new XElement("AgentCode", p.wAgentCode),
                                               new XElement("AgentName", p.wAgentCName),
                                               new XElement("AgentTelNo", p.wTel),
                                               new XElement("AgentType", p.wAgentType),
                                               new XElement("LevelType", p.wLevelType),
                                               new XElement("MonthlyInterest", p.wMthInterestAmt),
                                               new XElement("CashCredit", p.wCashLoanAmt),
                                               new XElement("UpLevelAgentInfo", p.wUpLvlAgentCName),
                                               //new XElement("AgentRelation", ""),
                                               new XElement("Rolling", p.wRolling),
                                               new XElement("TotalRolling", p.wRollingTotal),
                                               //new XElement("Location", ""),
                                               new XElement("ChipAmount_Book", p.wChip_B),
                                               new XElement("RollingLast7Days", p.wRollingPast7Day),
                                               //new XElement("FollowStatus", ""),
                                               new XElement("Remark", p.wRemark)
                                               ));
                    }
                }
            }
        }

        // 業務進步約見名單 (舊)
        private void GetAgentBookingProgressive() {
            if (string.IsNullOrEmpty(__year) || string.IsNullOrEmpty(__season)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("GetAgentBookingProgressive", 0, null, null, null, "", __year, __season, 0, 0);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("AgentCode", p.wAgentCode),
                                                new XElement("AgentName", p.wAgentCName),
                                                new XElement("AgentTelNo", p.wTel),
                                                new XElement("AgentLevelType", p.wAccountType),
                                                new XElement("AgentType", p.wAgentType),
                                                new XElement("LevelType", p.wLevelType),
                                                new XElement("CapitalStock", p.wCapitalAmt),
                                                new XElement("MonthlyInterest", p.wMthInterestAmt),
                                                new XElement("CasinoCreditAmount", p.wMasterCasinoCreditAmt),
                                                new XElement("CreditAmount", p.wCreditAmt),
                                                new XElement("CompanyCreditAmount", p.wCreditCapitalAmt),
                                                new XElement("CashCredit", p.wCashLoanAmt),
                                                new XElement("FreezeAmount", p.wFreezeAmt),
                                                //new XElement("RollingYear", ""),
                                                //new XElement("RollingMonth", ""),
                                                //new XElement("MonthlyRolling", ""),
                                                //new XElement("RollingPast3Months", p.wRollingPast3Month),
                                                //new XElement("RollingThisMonth", p.wRollingThisMonth),
                                                new XElement("WinLoss", p.wWinLoss),
                                                new XElement("CompanyWinLossRatio", p.wCompWinLossRatio),
                                                new XElement("CashIOUOut", p.wCashIOUOutAmt),
                                                new XElement("Rolling", p.wRolling),
                                                new XElement("RollingWithSubordinate", p.wRollingDnLvl),
                                                new XElement("TotalRolling", p.wRollingTotal),
                                                //new XElement("RollingDiffPercent", ""),
                                                new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                                new XElement("FollowMktAssissant", p.wFollowMktAssistant),
                                                //new XElement("FollowStatus", ""),
                                                new XElement("Remark", p.wRemark)
                                                ));
                    }
                }
            }
        }

        // 業績下跌 (舊)
        private void GetAgentBookingRegressive() {
            if (string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("GetAgentBookingRegressive", 0, null, null, null, __yearMth, "", "", 0, 0);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("AgentCode", p.wAgentCode),
                                                new XElement("AgentName", p.wAgentCName),
                                                new XElement("AgentTelNo", p.wTel),
                                                new XElement("AgentLevelType", p.wAccountType),
                                                new XElement("AgentType", p.wAgentType),
                                                new XElement("LevelType", p.wLevelType),
                                                new XElement("CapitalStock", p.wCapitalAmt),
                                                new XElement("MonthlyInterest", p.wMthInterestAmt),
                                                new XElement("CasinoCreditAmount", p.wMasterCasinoCreditAmt),
                                                new XElement("CreditAmount", p.wCreditAmt),
                                                new XElement("CompanyCreditAmount", p.wCreditCapitalAmt),
                                                new XElement("CashCredit", p.wCashLoanAmt),
                                                new XElement("FreezeAmount", p.wFreezeAmt),
                                                //new XElement("RollingYear", ""),
                                                //new XElement("RollingMonth", ""),
                                                //new XElement("MonthlyRolling", ""),
                                                new XElement("RollingPast3Months", p.wRollingPast3Month),
                                                new XElement("RollingThisMonth", p.wRollingThisMonth),
                                                new XElement("WinLoss", p.wWinLoss),
                                                new XElement("CompanyWinLossRatio", p.wCompWinLossRatio),
                                                new XElement("CashIOUOut", p.wCashIOUOutAmt),
                                                new XElement("Rolling", p.wRolling),
                                                new XElement("RollingWithSubordinate", p.wRollingDnLvl),
                                                new XElement("TotalRolling", p.wRollingTotal),
                                                //new XElement("RollingDiffPercent", ""),
                                                new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                                new XElement("FollowMktAssissant", p.wFollowMktAssistant),
                                                //new XElement("FollowStatus", ""),
                                                new XElement("Remark", p.wRemark),
                                                //new XElement("HasOverDue", ""),
                                                new XElement("MaxOverDueDays", p.wMaxOverdueDay),
                                                new XElement("TotalOverDueAmount", p.wTotOverdueAmt)
                                                ));
                    }
                }
            }
        }

        //欠M約見名單 (舊)
        private void GetMarkerOutstandingAppointment() {
            if (__fDate == DateTime.MinValue || __tDate == DateTime.MinValue) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("GetMarkerOutstandingAppointment", 0, null, __fDate, __tDate, "", "", "", 0, 0);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("AgentName", p.wAgentCName),
                                                new XElement("AgentCode", p.wAgentCode),
                                                new XElement("AgentTelNo", p.wTel),
                                                new XElement("LineGroup", p.wLineGrp),
                                                new XElement("LevelType", p.wLevelType),
                                                new XElement("AgentType", p.wAgentType),
                                                new XElement("CapitalStock", p.wCapitalAmt),
                                                new XElement("MonthlyInterest", p.wMthInterestAmt),
                                                new XElement("CasinoCreditAmount", p.wMasterCasinoCreditAmt),
                                                new XElement("CreditAmount", p.wCreditAmt),
                                                new XElement("CompanyCreditAmount", p.wCreditCapitalAmt),
                                                new XElement("CashCredit", p.wCashLoanAmt),
                                                new XElement("FreezeAmount", p.wFreezeAmt),
                                                new XElement("RollingPast3Months", p.wRollingPast3Month),
                                                //new XElement("AgentRelation", ""),
                                                //new XElement("CageRelation", ""),
                                                //new XElement("CageCredit", ""),
                                                new XElement("UpLevelAgentInfo", p.wUpLvlAgentCName),
                                                //new XElement("RollingDiffPercent", ""),
                                                new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                                new XElement("FollowMktAssissant", p.wFollowMktAssistant)
                                                ));
                    }
                }
            }
        }

        // 停M名單 (舊)
        private void GetNoMarkerList() {
            if (__fDate == DateTime.MinValue || __tDate == DateTime.MinValue) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("GetNoMarkerList", 0, null, __fDate, __tDate, "", "", "", 0, 0);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                 new XElement("AgentName", p.wAgentCName),
                                                 new XElement("AgentCode", p.wAgentCode),
                                                 new XElement("AgentTelNo", p.wTel),
                                                 new XElement("LineGroup", p.wLineGrp),
                                                 new XElement("CapitalStock", p.wCapitalAmt),
                                                 new XElement("MonthlyInterest", p.wMthInterestAmt),
                                                 new XElement("CasinoCreditAmount", p.wMasterCasinoCreditAmt),
                                                 new XElement("CreditAmount", p.wCreditAmt),
                                                 new XElement("CompanyCreditAmount", p.wCreditCapitalAmt),
                                                 new XElement("CashCredit", p.wCashLoanAmt),
                                                 new XElement("FreezeAmount", p.wFreezeAmt),
                                                 new XElement("RollingPast3Months", p.wRollingPast3Month),
                                                 new XElement("UpLevelAgentInfo", p.wUpLvlAgentCName),
                                                 new XElement("TotalOverDueAmount", p.wTotOverdueAmt),
                                                 new XElement("MaxOverdueDay", p.wMaxOverdueDay),
                                                 //new XElement("OverdueDayRepayAmount", ""),
                                                 new XElement("Remark", "")
                                                 //new XElement("FollowStatus", "")
                                                 ));
                    }
                }
            }
        }

        // 30天內首次批M戶口轉碼情況 (舊)
        private void GetLatest30DaysFirstMarkerAccount() {
            if (string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("GetLatest30DaysFirstMarkerAccount", 0, null, null, null, __yearMth, "", "", 0, 0);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("AgentName", p.wAgentCName),
                                                new XElement("AgentCode", p.wAgentCode),
                                                new XElement("AgentTelNo", p.wTel),
                                                new XElement("AgentLevelType", p.wAccountType),
                                                new XElement("LevelType", p.wLevelType),
                                                new XElement("AgentType", p.wAgentType),
                                                new XElement("CapitalStock", p.wCapitalAmt),
                                                new XElement("MonthlyInterest", p.wMthInterestAmt),
                                                new XElement("CasinoCreditAmount", p.wMasterCasinoCreditAmt),
                                                new XElement("CreditAmount", p.wCreditAmt),
                                                new XElement("CompanyCreditAmount", p.wCreditCapitalAmt),
                                                new XElement("CashCredit", p.wCashLoanAmt),
                                                new XElement("FreezeAmount", p.wFreezeAmt),
                                                new XElement("Rolling", p.wRolling),
                                                new XElement("RollingWithSubordinate", p.wRollingDnLvl),
                                                new XElement("TotalRolling", p.wRollingTotal),
                                                new XElement("WinLoss", p.wWinLoss),
                                                new XElement("CompanyWinLossRatio", p.wCompWinLossRatio),
                                                new XElement("TotalCashIOU", p.wCashIOUOutAmt)
                                                ));
                    }
                }
            }
        }

        // 已批額玩家戶口及轉碼 (舊)
        private void GetCreditAndRollingList() {
            if (string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("GetCreditAndRollingList", 0, null, null, null, __yearMth, "", "", 0, 0);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("AgentName", p.wAgentCName),
                                                new XElement("AgentCode", p.wAgentCode),
                                                new XElement("AgentTelNo", p.wTel),
                                                new XElement("LineGroup", p.wLineGrp),
                                                new XElement("CapitalStock", p.wCapitalAmt),
                                                new XElement("MonthlyInterest", p.wMthInterestAmt),
                                                new XElement("CasinoCreditAmount", p.wMasterCasinoCreditAmt),
                                                new XElement("CreditAmount", p.wCreditAmt),
                                                new XElement("CompanyCreditAmount", p.wCreditCapitalAmt),
                                                new XElement("CashCredit", p.wCashLoanAmt),
                                                new XElement("FreezeAmount", p.wFreezeAmt),
                                                new XElement("DepositCard", p.wChip_B),
                                                new XElement("WinLoss", p.wWinLoss),
                                                new XElement("CompanyWinLossRatio", p.wCompWinLossRatio),
                                                new XElement("RollingPast3Months", p.wRollingPast3Month),
                                                //new XElement("IOUCashTimes", ""),
                                                new XElement("IOUCashAmount", p.wCashIOUOutAmt),
                                                new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                                new XElement("FollowMktAssissant", p.wFollowMktAssistant)
                                                ));
                    }
                }
            }
        }

        //員工介紹ZZS戶口跟進 (舊)
        private void GetFollowZZSAccount() {
            if (string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("GetFollowZZSAccount", 0, null, null, null, __yearMth, "", "", 0, 0);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                               new XElement("AgentName", p.wAgentCName),
                                               new XElement("AgentCode", p.wAgentCode),
                                               new XElement("AgentTelNo", p.wTel),
                                               new XElement("LineGroup", p.wLineGrp),
                                               new XElement("CapitalStock", p.wCapitalAmt),
                                               new XElement("MonthlyInterest", p.wMthInterestAmt),
                                               new XElement("CasinoCreditAmount", p.wMasterCasinoCreditAmt),
                                               new XElement("CreditAmount", p.wCreditAmt),
                                               new XElement("CompanyCreditAmount", p.wCreditCapitalAmt),
                                               new XElement("CashCredit", p.wCashLoanAmt),
                                               new XElement("FreezeAmount", p.wFreezeAmt),
                                               new XElement("RollingPast3Months", p.wRollingPast3Month),
                                               new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                               new XElement("FollowMktAssissant", p.wFollowMktAssistant)
                                               ));
                    }
                }
            }
        }

        // 批碼金額及戶口 (舊)
        private void GetAgentCreditAmount() {
            if (string.IsNullOrEmpty(__year) || string.IsNullOrEmpty(__season)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("GetAgentCreditAmount", 0, null, null, null, "", __year, __season, 0, 0);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                               new XElement("AgentName", p.wAgentCName),
                                               new XElement("AgentCode", p.wAgentCode),
                                               new XElement("AgentTelNo", p.wTel),
                                               new XElement("LineGroup", p.wLineGrp),
                                               new XElement("CapitalStock", p.wCapitalAmt),
                                               new XElement("MonthlyInterest", p.wMthInterestAmt),
                                               new XElement("CasinoCreditAmount", p.wMasterCasinoCreditAmt),
                                               new XElement("CreditAmount", p.wCreditAmt),
                                               new XElement("CompanyCreditAmount", p.wCreditCapitalAmt),
                                               new XElement("CashCredit", p.wCashLoanAmt),
                                               new XElement("FreezeAmount", p.wFreezeAmt)
                                               ));
                    }
                }
            }
        }

        // 新批玩家戶口及轉碼 (舊)
        private void GetNewAgentCreditRolling() {
            if (string.IsNullOrEmpty(__year) || string.IsNullOrEmpty(__season)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("GetNewAgentCreditRolling", 0, null, null, null, "", __year, __season, 0, 0);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                               new XElement("AgentName", p.wAgentCName),
                                               new XElement("AgentCode", p.wAgentCode),
                                               new XElement("AgentTelNo", p.wTel),
                                               new XElement("LineGroup", p.wLineGrp),
                                               new XElement("CapitalStock", p.wCapitalAmt),
                                               new XElement("MonthlyInterest", p.wMthInterestAmt),
                                               new XElement("CasinoCreditAmount", p.wMasterCasinoCreditAmt),
                                               new XElement("CreditAmount", p.wCreditAmt),
                                               new XElement("CompanyCreditAmount", p.wCreditCapitalAmt),
                                               new XElement("CashCredit", p.wCashLoanAmt),
                                               new XElement("FreezeAmount", p.wFreezeAmt)
                                               ));
                    }
                }
            }
        }

        // 每月存款大於過期marker (舊)
        private void GetAgentChipBookMoreThanMarker() {
            if (string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("GetVVIPInDecreaseAgentList", 0, null, null, null, __yearMth, "", "", 0, 0);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("AgentName", p.wAgentCName),
                                                new XElement("AgentCode", p.wAgentCode),
                                                new XElement("AgentTelNo", p.wTel),
                                                new XElement("LineGroup", p.wLineGrp),
                                                new XElement("CreditAmount", p.wCreditAmt),
                                                new XElement("RefNo", p.wRefNo),
                                                new XElement("IOUOverDueAmount", p.wIOUOverDueAmt),
                                                new XElement("TotOverdueAmt", p.wTotOverdueAmt),
                                                new XElement("MaxOverdueDay", p.wMaxOverdueDay),
                                                new XElement("TotCashChip", p.wTotCashChip),
                                                new XElement("Interest", p.wMthInterestAmt)
                                                ));
                    }
                }
            }
        }

        private void GetAgentCreditHistory() {
            if ((string.IsNullOrEmpty(__agentCodeIn))) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                DateTime _fDate, _tDate;
                if (string.IsNullOrEmpty(__fmYearMth) || string.IsNullOrEmpty(__toYearMth)) {
                    _fDate = DateTime.Today.AddYears(-1).AddDays(1);
                    _tDate = DateTime.Today;
                } else {
                    _fDate = DateTime.ParseExact(__fmYearMth + "01", "yyyyMMdd", null, DateTimeStyles.None);
                    _tDate = DateTime.ParseExact(__toYearMth + "01", "yyyyMMdd", null, DateTimeStyles.None);
                    _tDate = _tDate.AddMonths(1);
                    _tDate = _tDate.AddDays(-1);
                }

                List<GetAgentCredit_ByFilterResult> _result = _webApiInfo.GetAgentCredit_ByFilter(new GetAgentCredit_ByFilterRt {
                    pAgentCodeIn = __agentCodeIn,
                    pDateFrom = _fDate,
                    pDateTo = _tDate,
                    RowID = null,
                    pStatus = null
                }, ref __errMsg);

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("agentCodeIn", p.wAgentCodeIn),
                                            new XElement("agentCode_Display", p.wAgentCode_Display),
                                            new XElement("agentCName", p.wCName),
                                            new XElement("agentEName", p.wEName),
                                            new XElement("curDateTime", p.wCurDateTime.ToString(ConstantString.STR_DATEMINUTE)),
                                            new XElement("status", p.wStatus),
                                            new XElement("creditAmt", p.wCreditAmt),
                                            new XElement("creditAmtDiff", p.wCreditAmtDiff),
                                            new XElement("cashLoanAmt", p.wCashLoanAmt),
                                            new XElement("cashLoanAmtDiff", p.wCashLoanAmtDiff),
                                            new XElement("capitalAmt", p.wCapitalAmt),
                                            new XElement("capitalAmtDiff", p.wCapitalAmtDiff),
                                            new XElement("uRemark", p.wURemark == "PAUSE" ? Lang.txtCreditTypeStopM : p.wURemark == "CIOU" ? Lang.txtRollTypeCodeCIOU : Lang.global_txtEmptyString),
                                            new XElement("uRemarkDiff", p.wURemarkDiff == "PAUSE" ? Lang.txtCreditTypeStopM : p.wURemark == "CIOU" ? Lang.txtRollTypeCodeCIOU : Lang.global_txtEmptyString),
                                            new XElement("creditCapitalAmt", p.wCreditCapitalAmt),
                                            new XElement("creditCapitalAmtDiff", p.wCreditCapitalAmtDiff),
                                            new XElement("mthInterestAmt", p.wMthInterestAmt),
                                            new XElement("mthInterestAmtDiff", p.wMthInterestAmtDiff),
                                            new XElement("masterCasinoCreditAmt", p.wMasterCasinoCreditAmt),
                                            new XElement("masterCasinoCreditAmtDiff", p.wMasterCasinoCreditAmtDiff),
                                            new XElement("creditAmtYellow", p.wCreditAmtYellow),
                                            new XElement("creditAmtYellowDiff", p.wCreditAmtYellowDiff),
                                            new XElement("creditYellow_Type", p.wCreditYellow_Type == "1" ? Lang.txtCommon : p.wCreditYellow_Type == "2" ? Lang.txtSettleAlone : Lang.global_txtEmptyString),
                                            new XElement("creditYellow_TypeDiff", p.wCreditYellow_TypeDiff == "1" ? Lang.txtCommon : p.wCreditYellow_Type == "2" ? Lang.txtSettleAlone : Lang.global_txtEmptyString),
                                            new XElement("creditAmtForeign", p.wCreditAmtForeign),
                                            new XElement("creditAmtForeignDiff", p.wCreditAmtForeignDiff),
                                            new XElement("creditForeign_Type", p.wCreditForeign_Type == "1" ? Lang.txtCommon : Lang.global_txtEmptyString),
                                            new XElement("creditForeign_TypeDiff", p.wCreditForeign_TypeDiff == "1" ? Lang.txtCommon : Lang.global_txtEmptyString),
                                            new XElement("remark", p.wRemark)
                                            ));
                }
            }
        }

        private void GetAgentCredit() {
            if ((string.IsNullOrEmpty(__agentCodeIn))) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                GetAgentSummary_CreditRt _crt = new GetAgentSummary_CreditRt() { pAgentCodeIn = __agentCodeIn, pIsUpAgent = "N" };
                List<GetCRMAgentCreditResult> _result = _webApiInfo.GetCRMAgentCredit(new GetCRMAgentCodeInRt() { pAgentCodeIn = __agentCodeIn }, ref __errMsg);
                List<GetAgentSummaryCredit_UpLvlResult> _agentSummaryCredit_UpLvl = _webApiInfo.GetAgentSummaryCredit_UpLvl(_crt, ref __errMsg);

                List<GetAgentSummaryCredit_UpLvl_AgentLevelResult> _agentLevel = _webApiInfo.GetAgentSummaryCredit_UpLvl_AgentLevel(_crt, ref __errMsg);
                List<GetAgentSummaryCredit_UpLvl_DtlResult> _agentSummaryCredit_UpLvl_Dtl = _webApiInfo.GetAgentSummaryCredit_UpLvl_Dtl(_crt, ref __errMsg)
                    .Where(q => (q.wIsNormalM == "N" && q.wIOUType == "FM") || (q.wIsNormalM == "Y" && q.wIOUType == "IOU")).ToList();
                decimal _overCredit = 0;
                //For Cal wOverCredit (The Amount = 唱M 的已超額 只計萛 M數 不會加埋營運,個人及海外)
                //Update wRealInterest to 0
                foreach (var _CreditHeader in _agentSummaryCredit_UpLvl) {
                    if (_CreditHeader.wAgentCodeIn == __agentCodeIn) {
                        _CreditHeader.wRealDLCapital = 0;
                        _CreditHeader.wRealMonthlyInterest = 0;
                    } else {
                        _CreditHeader.wRealDLCapital = _CreditHeader.wCapitalAmt ?? 0;
                        _CreditHeader.wRealMonthlyInterest = _CreditHeader.wMthInterestAmt ?? 0;
                    }
                    _CreditHeader.wTtlCreditAmt = (decimal)(_CreditHeader.wCapitalAmt + _CreditHeader.wMasterCasinoCreditAmt + _CreditHeader.wCreditCapitalAmt + _CreditHeader.wMthInterestAmt + _CreditHeader.wNonGroupCreditAmt);
                }

                //Update wRealOutStanding  = wOutStanding and wRealDeduction = 0
                foreach (var _CreditDetail in _agentSummaryCredit_UpLvl_Dtl) {
                    //_CreditDetail.wRealOutStanding = _CreditDetail.wOutstanding ?? 0;
                    //_CreditDetail.wRealDeduction = 0;
                    _CreditDetail.wRealOutStanding = _CreditDetail.wOutstanding ?? 0;
                    if (_CreditDetail.wTranType == "TSO" || _CreditDetail.wTranType == "CWO") {
                        _CreditDetail.wRealOutStanding = _CreditDetail.wRealOutStanding * -1;
                    }
                    _CreditDetail.wRealDeduction = 0;
                }

                //用凍M減M
                List<GetAgentSummaryCredit_UpLvl_DtlResult> _loopFreeze = (from a1 in _agentSummaryCredit_UpLvl_Dtl
                                                                           where a1.wRealOutStanding != 0 && a1.wIsFreeze == "Y"
                                                                           select a1).OrderBy(q => q.wCurDateTime).ToList();
                foreach (var _CreditDetailFreeze in _loopFreeze) {
                    List<GetAgentSummaryCredit_UpLvl_DtlResult> _loopFreezeDtl = (from a1 in _agentSummaryCredit_UpLvl_Dtl
                                                                                  where a1.wRealOutStanding != 0 && a1.wIsFreeze == "N" && a1.wRefNo == _CreditDetailFreeze.wRefNo
                                                                                  select a1).ToList();
                    foreach (var _CreditDetailFreezeM in _loopFreezeDtl) {
                        if (_CreditDetailFreeze.wRealOutStanding != 0 && _CreditDetailFreezeM.wRealOutStanding != 0) {

                            _CreditDetailFreezeM.wRealDeduction = _CreditDetailFreezeM.wRealDeduction + _CreditDetailFreeze.wRealOutStanding;
                            _CreditDetailFreezeM.wRealOutStanding = _CreditDetailFreezeM.wRealOutStanding - _CreditDetailFreeze.wRealOutStanding;
                            _CreditDetailFreeze.wRealDeduction = _CreditDetailFreeze.wRealOutStanding;
                            _CreditDetailFreeze.wRealOutStanding = 0;

                        }
                    }
                }

                int _AgentLvl;

                if (_agentSummaryCredit_UpLvl.Count() > 0) {
                    _AgentLvl = (int)_agentSummaryCredit_UpLvl.Where(q => q.wAgentCodeIn == __agentCodeIn).FirstOrDefault().wAgentLevel;
                    List<GetAgentSummaryCredit_UpLvlResult> _loopHeader = _agentSummaryCredit_UpLvl.OrderByDescending(q => q.wAgentLevel).ToList();
                    foreach (var _CreditHeader in _loopHeader) {

                        List<GetAgentSummaryCredit_UpLvl_AgentLevelResult> _tmpAgentLevel = _agentLevel.Where(q => q.wLvlAgentCodeIn == _CreditHeader.wAgentCodeIn).ToList();


                        if (_agentSummaryCredit_UpLvl.Where(q => ((q.wAgentLevel < _AgentLvl || q.wAgentCodeIn == __agentCodeIn) && q.wAgentCodeIn == _CreditHeader.wAgentCodeIn)).Count() > 0) {

                            GetAgentSummaryCredit_UpLvlResult _data = _agentSummaryCredit_UpLvl.Where(q => q.wAgentCodeIn == _CreditHeader.wAgentCodeIn).FirstOrDefault();
                            _data.wTtlOutstanding = (from a1 in _agentSummaryCredit_UpLvl_Dtl
                                                     join a2 in _tmpAgentLevel on a1.wAgentCodeIn equals a2.wAgentCodeIn
                                                     where a1.wRealOutStanding != 0 && a1.wIsFreeze == "N" && (a1.wTranType != "TSO" && a1.wTranType != "CWO")
                                                     select a1.wRealOutStanding).Sum();
                            _data.wTtlOverOutstanding = (decimal)_data.wTtlCreditAmt - _data.wTtlOutstanding;

                            _data.wTtlExpireOutstanding = (from a1 in _agentSummaryCredit_UpLvl_Dtl
                                                           join a2 in _tmpAgentLevel on a1.wAgentCodeIn equals a2.wAgentCodeIn
                                                           where a1.wRealOutStanding != 0 && a1.wIsFreeze == "N" && (a1.wTranType != "TSO" && a1.wTranType != "CWO") && a1.wExpriedDay < 0
                                                           select a1.wRealOutStanding).Sum();

                            _data.wTtlSettleStatusOutstanding = ((from a1 in _agentSummaryCredit_UpLvl_Dtl
                                                                  join a2 in _tmpAgentLevel on a1.wAgentCodeIn equals a2.wAgentCodeIn
                                                                  where (a1.wTranType != "TSO" && a1.wTranType != "CWO") &&
                                                                  a1.wIsFreeze == "N" && a1.wIsCheckOut == "N"
                                                                  select a1.wOutstanding).Sum() ?? 0);

                            _data.wTtlIOUStore = ((from a1 in _agentSummaryCredit_UpLvl_Dtl
                                                   join a2 in _tmpAgentLevel on a1.wAgentCodeIn equals a2.wAgentCodeIn
                                                   where (a1.wTranType == "TSO" || a1.wTranType == "CWO") &&
                                                   a1.wIsFreeze == "N"
                                                   select a1.wOutstanding).Sum() ?? 0) * -1;
                        }


                        //List<spqGetAgentSummaryCredit_UpLvl_DtlResult> _loop = (from a1 in _agentSummaryCredit_UpLvl_Dtl
                        //                                                        join a2 in _tmpAgentLevel on a1.wAgentCodeIn equals a2.wAgentCodeIn
                        //                                                        where (a1.wTranType != "TSO" && a1.wTranType != "CWO") && a1.wRealOutStanding != 0 &&
                        //                                                         a1.wIsFreeze == "N" && a1.wIsCheckOut == "Y"
                        //                                                        select a1).OrderBy(q => q.wCurDateTime).ToList();
                        List<GetAgentSummaryCredit_UpLvl_DtlResult> _loop = (from a1 in _agentSummaryCredit_UpLvl_Dtl
                                                                             join a2 in _tmpAgentLevel on a1.wAgentCodeIn equals a2.wAgentCodeIn
                                                                             where (a1.wTranType != "TSO" && a1.wTranType != "CWO") && a1.wRealOutStanding != 0 &&
                                                                              a1.wIsFreeze == "N"
                                                                             select a1).OrderBy(q => q.wCurDateTime).ToList();

                        //用月息減 IOU
                        foreach (var _CreditDetail in _loop) {
                            if (_CreditHeader.wRealMonthlyInterest > 0) {
                                decimal _tmpRealMonthlyInterest = _CreditHeader.wRealMonthlyInterest;
                                _CreditHeader.wRealMonthlyInterest = _CreditHeader.wRealMonthlyInterest - _CreditDetail.wRealOutStanding;
                                if (_CreditHeader.wRealMonthlyInterest > 0) {

                                    _CreditDetail.wRealDeduction = _CreditDetail.wRealDeduction + _CreditDetail.wRealOutStanding;
                                    _CreditDetail.wRealOutStanding = 0;
                                } else if (_CreditHeader.wRealMonthlyInterest < 0) {
                                    _CreditDetail.wRealDeduction = _CreditDetail.wRealDeduction + _tmpRealMonthlyInterest;
                                    _CreditDetail.wRealOutStanding = _CreditHeader.wRealMonthlyInterest * -1;
                                    _CreditHeader.wRealMonthlyInterest = 0;
                                } else if (_CreditHeader.wRealMonthlyInterest == 0) {
                                    _CreditDetail.wRealDeduction = _CreditDetail.wRealDeduction + _CreditDetail.wRealOutStanding;
                                    _CreditDetail.wRealOutStanding = 0;
                                }
                            }
                        }

                        //List<spqGetAgentSummaryCredit_UpLvl_DtlResult> _loopShare = (from a1 in _agentSummaryCredit_UpLvl_Dtl
                        //                                                             join a2 in _tmpAgentLevel on a1.wAgentCodeIn equals a2.wAgentCodeIn
                        //                                                             where (a1.wTranType != "TSO" && a1.wTranType != "CWO") && a1.wRealOutStanding != 0 &&
                        //                                                              a1.wIsFreeze == "N" && a1.wIsCheckOut == "Y"
                        //                                                             select a1).OrderBy(q => q.wCurDateTime).ToList();
                        List<GetAgentSummaryCredit_UpLvl_DtlResult> _loopShare = (from a1 in _agentSummaryCredit_UpLvl_Dtl
                                                                                  join a2 in _tmpAgentLevel on a1.wAgentCodeIn equals a2.wAgentCodeIn
                                                                                  where (a1.wTranType != "TSO" && a1.wTranType != "CWO") && a1.wRealOutStanding != 0 &&
                                                                                   a1.wIsFreeze == "N"
                                                                                  select a1).OrderBy(q => q.wCurDateTime).ToList();


                        //用下線股本減 IOU
                        foreach (var _CreditDetail in _loopShare) {
                            if (_CreditHeader.wRealDLCapital > 0) {
                                decimal _tmpRealDLCapital = _CreditHeader.wRealDLCapital;
                                _CreditHeader.wRealDLCapital = _CreditHeader.wRealDLCapital - _CreditDetail.wRealOutStanding;
                                if (_CreditHeader.wRealDLCapital > 0) {
                                    _CreditDetail.wRealDeduction = _CreditDetail.wRealDeduction + _CreditDetail.wRealOutStanding;
                                    _CreditDetail.wRealOutStanding = 0;
                                } else if (_CreditHeader.wRealDLCapital < 0) {
                                    _CreditDetail.wRealDeduction = _CreditDetail.wRealDeduction + _tmpRealDLCapital;
                                    _CreditDetail.wRealOutStanding = _CreditHeader.wRealDLCapital * -1;
                                    _CreditHeader.wRealDLCapital = 0;
                                } else if (_CreditHeader.wRealDLCapital == 0) {
                                    _CreditDetail.wRealDeduction = _CreditDetail.wRealDeduction + _CreditDetail.wRealOutStanding;
                                    _CreditDetail.wRealOutStanding = 0;
                                }
                            }
                        }
                    }
                    _overCredit = _agentSummaryCredit_UpLvl.Where(q => q.wAgentCodeIn == __agentCodeIn).FirstOrDefault().wTtlOverOutstanding;

                }
                if (_overCredit > 0) {
                    _overCredit = 0;
                }
                //////////////////////////////////////////////////////////////////////////////////

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("totalCredit", p.wTotalCredit),
                                            new XElement("cashIOUOutstanding", p.wCashIOU),
                                            new XElement("soleIOUOutstanding", p.wSoleIOU),
                                            new XElement("overCredit", _overCredit),
                                            new XElement("overdueIOU", p.wOverdueIOU),
                                            new XElement("notCheckedOut", p.wNotCheckedOut),
                                            new XElement("tempStore", p.wTempStore)
                                            ));
                }
            }
        }

        // C1 VIP轉碼不達標
        private void GetVIPSubstandardRolling() {
            if (string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("VIPSubstandardRolling", 0, null, null, null, __yearMth, "", "", 0, __page);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("AgentCode", p.wAgentCode),
                                                new XElement("AgentName", p.wAgentCName),
                                                new XElement("TelNo", p.wTel),
                                                new XElement("Province", p.wProvince),
                                                new XElement("AccountType", p.wAccountType),
                                                new XElement("AgentType", p.wAgentType),
                                                new XElement("LevelType", p.wLevelType),
                                                new XElement("Capital", p.wCapitalAmt),
                                                new XElement("Capital_Diff", p.wCapitalAmtDiff),
                                                new XElement("MonthlyInterest", p.wMthInterestAmt),
                                                new XElement("MonthlyInterest_Diff", p.wMthInterestAmtDiff),
                                                new XElement("CasinoCredit", p.wMasterCasinoCreditAmt),
                                                new XElement("CasinoCredit_Diff", p.wMasterCasinoCreditAmtDiff),
                                                new XElement("Credit", p.wCreditAmt),
                                                new XElement("Credit_Diff", p.wCreditAmtDiff),
                                                new XElement("UCredit", p.wCreditCapitalAmt),
                                                new XElement("UCredit_Diff", p.wCreditCapitalAmtDiff),
                                                new XElement("CashLoan", p.wCashLoanAmt),
                                                new XElement("CashLoan_Diff", p.wCashLoanAmtDiff),
                                                new XElement("OperateCredit", p.wCreditAmtYellow),
                                                new XElement("OperateCredit_Diff", p.wCreditAmtYellowDiff),
                                                new XElement("ForeignCredit", p.wCreditAmtForeign),
                                                new XElement("ForeignCredit_Diff", p.wCreditAmtForeignDiff),
                                                new XElement("FreezeCredit", p.wFreezeAmt),
                                                new XElement("MaxOverdueDay", p.wMaxOverdueDay),
                                                new XElement("TotalOverdueIOU", p.wTotOverdueAmt),
                                                new XElement("RollingPast3Month", p.wRollingPrevious3Month),
                                                new XElement("WinlossPast3Month", p.wWinlossPrevious3Month),
                                                new XElement("CompWinlossRatioPast3Month", p.wCompWinLossRatioPrevious3Month),
                                                new XElement("RollingPast2Month", p.wRollingPrevious2Month),
                                                new XElement("WinlossPast2Month", p.wWinlossPrevious2Month),
                                                new XElement("CompWinlossRatioPast2Month", p.wCompWinLossRatioPrevious2Month),
                                                new XElement("RollingLastMonth", p.wRollingPrevious1Month),
                                                new XElement("WinlossLastMonth", p.wWinlossPrevious1Month),
                                                new XElement("CompWinlossRatioLastMonth", p.wCompWinLossRatioPrevious1Month),
                                                new XElement("RollingThisMonth", p.wRollingThisMonth),
                                                new XElement("WinlossThisMonth", p.wWinlossThisMonth),
                                                new XElement("CompWinlossRatioThisMonth", p.wCompWinLossRatioThisMonth),
                                                new XElement("CheckInPast3Month", p.wCheckInCntPrevious3Month),
                                                new XElement("CheckInPast2Month", p.wCheckInCntPrevious2Month),
                                                new XElement("CheckInPast1Month", p.wCheckInCntPrevious1Month),
                                                new XElement("CheckInPastThisMonth", p.wCheckInCntThisMonth),
                                                new XElement("LastCheckInDate", p.wLastCheckInDateTime),
                                                new XElement("CashReturnIOUCount", p.wCashIOUOutCnt),
                                                new XElement("TotalCashReturnIOU", p.wCashIOUOutAmt),
                                                new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                                new XElement("FollowMktAssissant", p.wFollowMktAssistant),
                                                new XElement("Remark", p.wRemark),
                                                new XElement("RelativesEmployedbySuncity", p.wIsEmployed)
                                                ));
                    }
                }
            }
        }

        // C2 有批額入場次數排名
        private void GetAgentCheckInRanking() {
            if (string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("AgentCheckInRanking", 0, null, null, null, __yearMth, "", "", 0, __page);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("AgentCode", p.wAgentCode),
                                                new XElement("AgentName", p.wAgentCName),
                                                new XElement("TelNo", p.wTel),
                                                new XElement("Province", p.wProvince),
                                                new XElement("LineGroup", p.wShareGrp),
                                                new XElement("AgentType", p.wAgentType),
                                                new XElement("AccountType", p.wAccountType),
                                                new XElement("LevelType", p.wLevelType),
                                                new XElement("Capital", p.wCapitalAmt),
                                                new XElement("Capital_Diff", p.wCapitalAmtDiff),
                                                new XElement("MonthlyInterest", p.wMthInterestAmt),
                                                new XElement("MonthlyInterest_Diff", p.wMthInterestAmtDiff),
                                                new XElement("CasinoCredit", p.wMasterCasinoCreditAmt),
                                                new XElement("CasinoCredit_Diff", p.wMasterCasinoCreditAmtDiff),
                                                new XElement("Credit", p.wCreditAmt),
                                                new XElement("Credit_Diff", p.wCreditAmtDiff),
                                                new XElement("UCredit", p.wCreditCapitalAmt),
                                                new XElement("UCredit_Diff", p.wCreditCapitalAmtDiff),
                                                new XElement("CashLoan", p.wCashLoanAmt),
                                                new XElement("CashLoan_Diff", p.wCashLoanAmtDiff),
                                                new XElement("OperateCredit", p.wCreditAmtYellow),
                                                new XElement("OperateCredit_Diff", p.wCreditAmtYellowDiff),
                                                new XElement("ForeignCredit", p.wCreditAmtForeign),
                                                new XElement("ForeignCredit_Diff", p.wCreditAmtForeignDiff),
                                                new XElement("FreezeCredit", p.wFreezeAmt),
                                                new XElement("RollingLastMonth", p.wRollingPrevious1Month),
                                                new XElement("WinlossLastMonth", p.wWinlossPrevious1Month),
                                                new XElement("CompWinlossRatioLastMonth", p.wCompWinLossRatioPrevious1Month),
                                                new XElement("RollingThisMonth", p.wRollingThisMonth),
                                                new XElement("WinlossThisMonth", p.wWinlossThisMonth),
                                                new XElement("CompWinlossRatioThisMonth", p.wCompWinLossRatioThisMonth),
                                                new XElement("CashReturnIOUCount", p.wCashIOUOutCnt),
                                                new XElement("TotalCashReturnIOU", p.wCashIOUOutAmt),
                                                new XElement("CheckInCapital", p.wCapitalCheckIn),
                                                new XElement("CheckInPast1Month", p.wCheckInCntPrevious1Month),
                                                new XElement("CheckInPastThisMonth", p.wCheckInCntThisMonth),
                                                new XElement("LastCheckInDate", p.wLastCheckInDateTime),
                                                new XElement("TopCheckInCapital", p.wCapitalMax),
                                                new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                                new XElement("FollowMktAssissant", p.wFollowMktAssistant),
                                                new XElement("Remark", p.wRemark),
                                                new XElement("RelativesEmployedbySuncity", p.wIsEmployed)
                                                ));
                    }
                }
            }
        }

        // C3 有批額轉碼排名
        private void GetAgentCheckInRolling() {
            if (string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("AgentCheckInRolling", 0, null, null, null, __yearMth, "", "", 0, __page);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("AgentCode", p.wAgentCode),
                                                new XElement("AgentName", p.wAgentCName),
                                                new XElement("TelNo", p.wTel),
                                                new XElement("Province", p.wProvince),
                                                new XElement("LineGroup", p.wShareGrp),
                                                new XElement("AgentType", p.wAgentType),
                                                new XElement("LevelType", p.wLevelType),
                                                new XElement("AccountType", p.wAccountType),
                                                new XElement("MonthlyInterest", p.wMthInterestAmt),
                                                new XElement("MonthlyInterest_Diff", p.wMthInterestAmtDiff),
                                                new XElement("CasinoCredit", p.wMasterCasinoCreditAmt),
                                                new XElement("CasinoCredit_Diff", p.wMasterCasinoCreditAmtDiff),
                                                new XElement("Credit", p.wCreditAmt),
                                                new XElement("Credit_Diff", p.wCreditAmtDiff),
                                                new XElement("UCredit", p.wCreditCapitalAmt),
                                                new XElement("UCredit_Diff", p.wCreditCapitalAmtDiff),
                                                new XElement("CashLoan", p.wCashLoanAmt),
                                                new XElement("CashLoan_Diff", p.wCashLoanAmtDiff),
                                                new XElement("OperateCredit", p.wCreditAmtYellow),
                                                new XElement("OperateCredit_Diff", p.wCreditAmtYellowDiff),
                                                new XElement("ForeignCredit", p.wCreditAmtForeign),
                                                new XElement("ForeignCredit_Diff", p.wCreditAmtForeignDiff),
                                                new XElement("FreezeCredit", p.wFreezeAmt),
                                                new XElement("RollingCashIOU", p.wRollingCashIOU),
                                                new XElement("RollingLastMonth", p.wRollingPrevious1Month),
                                                new XElement("WinlossLastMonth", p.wWinlossPrevious1Month),
                                                new XElement("CompWinlossRatioLastMonth", p.wCompWinLossRatioPrevious1Month),
                                                new XElement("RollingThisMonth", p.wRollingThisMonth),
                                                new XElement("WinlossThisMonth", p.wWinlossThisMonth),
                                                new XElement("CompWinlossRatioThisMonth", p.wCompWinLossRatioThisMonth),
                                                new XElement("CashReturnIOUCount", p.wCashIOUOutCnt),
                                                new XElement("TotalCashReturnIOU", p.wCashIOUOutAmt),
                                                new XElement("CheckInPast1Month", p.wCheckInCntPrevious1Month),
                                                new XElement("CheckInPastThisMonth", p.wCheckInCntThisMonth),
                                                new XElement("LastCheckInDate", p.wLastCheckInDateTime),
                                                new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                                new XElement("FollowMktAssissant", p.wFollowMktAssistant),
                                                new XElement("Remark", p.wRemark),
                                                new XElement("RelativesEmployedbySuncity", p.wIsEmployed)
                                                ));
                    }
                }
            }
        }

        // C4 有額無過期無用名單
        private void GetAgentHasCreditNoRolling() {
            if (string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("AgentHasCreditNoRolling", 0, null, null, null, __yearMth, "", "", 0, __page);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("AgentCode", p.wAgentCode),
                                                new XElement("AgentName", p.wAgentCName),
                                                new XElement("TelNo", p.wTel),
                                                new XElement("Province", p.wProvince),
                                                new XElement("LineGroup", p.wShareGrp),
                                                new XElement("AgentType", p.wAgentType),
                                                new XElement("LevelType", p.wLevelType),
                                                new XElement("AccountType", p.wAccountType),
                                                new XElement("Capital", p.wCapitalAmt),
                                                new XElement("Capital_Diff", p.wCapitalAmtDiff),
                                                new XElement("MonthlyInterest", p.wMthInterestAmt),
                                                new XElement("MonthlyInterest_Diff", p.wMthInterestAmtDiff),
                                                new XElement("CasinoCredit", p.wMasterCasinoCreditAmt),
                                                new XElement("CasinoCredit_Diff", p.wMasterCasinoCreditAmtDiff),
                                                new XElement("Credit", p.wCreditAmt),
                                                new XElement("Credit_Diff", p.wCreditAmtDiff),
                                                new XElement("UCredit", p.wCreditCapitalAmt),
                                                new XElement("UCredit_Diff", p.wCreditCapitalAmtDiff),
                                                new XElement("CashLoan", p.wCashLoanAmt),
                                                new XElement("CashLoan_Diff", p.wCashLoanAmtDiff),
                                                new XElement("OperateCredit", p.wCreditAmtYellow),
                                                new XElement("OperateCredit_Diff", p.wCreditAmtYellowDiff),
                                                new XElement("ForeignCredit", p.wCreditAmtForeign),
                                                new XElement("ForeignCredit_Diff", p.wCreditAmtForeignDiff),
                                                new XElement("FreezeCredit", p.wFreezeAmt),
                                                new XElement("RollingLastMonth", p.wRollingPrevious1Month),
                                                new XElement("WinlossLastMonth", p.wWinlossPrevious1Month),
                                                new XElement("CompWinlossRatioLastMonth", p.wCompWinLossRatioPrevious1Month),
                                                new XElement("RollingThisMonth", p.wRollingThisMonth),
                                                new XElement("WinlossThisMonth", p.wWinlossThisMonth),
                                                new XElement("CompWinlossRatioThisMonth", p.wCompWinLossRatioThisMonth),
                                                new XElement("CheckInPast1Month", p.wCheckInCntPrevious1Month),
                                                new XElement("CheckInPastThisMonth", p.wCheckInCntThisMonth),
                                                new XElement("LastCheckInDate", p.wLastCheckInDateTime),
                                                new XElement("LastTranscationDate", p.wLastCheckInDateTime),
                                                new XElement("LastIOUDate", p.wLastIOUDateTime),
                                                new XElement("MaxOverdueDay", p.wMaxOverdueDay),
                                                new XElement("TotalOverdueIOU", p.wTotOverdueAmt),
                                                new XElement("CashReturnIOUCount", p.wCashIOUOutCnt),
                                                new XElement("TotalCashReturnIOU", p.wCashIOUOutAmt),
                                                new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                                new XElement("FollowMktAssissant", p.wFollowMktAssistant),
                                                new XElement("RelativesEmployedbySuncity", p.wIsEmployed)
                                                ));
                    }
                }
            }
        }

        // C5 借貸戶口轉碼倍數表
        private void GetAgentRollingToCreditRatio() {
            if (string.IsNullOrEmpty(__yearMth) || (__amount <= 0) || !__hasAmount) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("AgentRollingToCreditRatio", 0, null, null, null, __yearMth, "", "", __amount, __page);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("AgentCode", p.wAgentCode),
                                                new XElement("AgentName", p.wAgentCName),
                                                new XElement("TelNo", p.wTel),
                                                new XElement("Province", p.wProvince),
                                                new XElement("LineGroup", p.wShareGrp),
                                                new XElement("AgentType", p.wAgentType),
                                                new XElement("LevelType", p.wLevelType),
                                                new XElement("AccountType", p.wAccountType),
                                                new XElement("Capital", p.wCapitalAmt),
                                                new XElement("Capital_Diff", p.wCapitalAmtDiff),
                                                new XElement("MonthlyInterest", p.wMthInterestAmt),
                                                new XElement("MonthlyInterest_Diff", p.wMthInterestAmtDiff),
                                                new XElement("CasinoCredit", p.wMasterCasinoCreditAmt),
                                                new XElement("CasinoCredit_Diff", p.wMasterCasinoCreditAmtDiff),
                                                new XElement("Credit", p.wCreditAmt),
                                                new XElement("Credit_Diff", p.wCreditAmtDiff),
                                                new XElement("UCredit", p.wCreditCapitalAmt),
                                                new XElement("UCredit_Diff", p.wCreditCapitalAmtDiff),
                                                new XElement("CashLoan", p.wCashLoanAmt),
                                                new XElement("CashLoan_Diff", p.wCashLoanAmtDiff),
                                                new XElement("OperateCredit", p.wCreditAmtYellow),
                                                new XElement("OperateCredit_Diff", p.wCreditAmtYellowDiff),
                                                new XElement("ForeignCredit", p.wCreditAmtForeign),
                                                new XElement("ForeignCredit_Diff", p.wCreditAmtForeignDiff),
                                                new XElement("FreezeCredit", p.wFreezeAmt),
                                                new XElement("RollingLastMonth", p.wRollingPrevious1Month),
                                                new XElement("WinlossLastMonth", p.wWinlossPrevious1Month),
                                                new XElement("CompWinlossRatioLastMonth", p.wCompWinLossRatioPrevious1Month),
                                                new XElement("RollingThisMonth", p.wRollingThisMonth),
                                                new XElement("WinlossThisMonth", p.wWinlossThisMonth),
                                                new XElement("CompWinlossRatioThisMonth", p.wCompWinLossRatioThisMonth),
                                                new XElement("CheckInPast1Month", p.wCheckInCntPrevious1Month),
                                                new XElement("CheckInPastThisMonth", p.wCheckInCntThisMonth),
                                                new XElement("LastCheckInDate", p.wLastCheckInDateTime),
                                                new XElement("MaxOverdueDay", p.wMaxOverdueDay),
                                                new XElement("TotalOverdueIOU", p.wTotOverdueAmt),
                                                new XElement("RollingToCashLoanRatio", p.wRollToCash),
                                                new XElement("RollingToCreditRatio", p.wRollToIOU),
                                                new XElement("CashLoanToCreditRatio", p.wRollCashToIOU),
                                                new XElement("CashReturnIOUCount", p.wCashIOUOutCnt),
                                                new XElement("TotalCashReturnIOU", p.wCashIOUOutAmt),
                                                new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                                new XElement("FollowMktAssissant", p.wFollowMktAssistant),
                                                new XElement("RelativesEmployedbySuncity", p.wIsEmployed)
                                                ));
                    }
                }
            }
        }

        // C6 已批玩家戶口名單
        private void GetAgentHasCreditRolling() {
            if (string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("AgentHasCreditRolling", 0, null, null, null, __yearMth, "", "", 0, __page);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("AgentCode", p.wAgentCode),
                                                new XElement("AgentName", p.wAgentCName),
                                                new XElement("TelNo", p.wTel),
                                                new XElement("Province", p.wProvince),
                                                new XElement("LineGroup", p.wShareGrp),
                                                new XElement("AccountType", p.wAccountType),
                                                new XElement("Capital", p.wCapitalAmt),
                                                new XElement("Capital_Diff", p.wCapitalAmtDiff),
                                                new XElement("MonthlyInterest", p.wMthInterestAmt),
                                                new XElement("MonthlyInterest_Diff", p.wMthInterestAmtDiff),
                                                new XElement("CasinoCredit", p.wMasterCasinoCreditAmt),
                                                new XElement("CasinoCredit_Diff", p.wMasterCasinoCreditAmtDiff),
                                                new XElement("Credit", p.wCreditAmt),
                                                new XElement("Credit_Diff", p.wCreditAmtDiff),
                                                new XElement("UCredit", p.wCreditCapitalAmt),
                                                new XElement("UCredit_Diff", p.wCreditCapitalAmtDiff),
                                                new XElement("CashLoan", p.wCashLoanAmt),
                                                new XElement("CashLoan_Diff", p.wCashLoanAmtDiff),
                                                new XElement("OperateCredit", p.wCreditAmtYellow),
                                                new XElement("OperateCredit_Diff", p.wCreditAmtYellowDiff),
                                                new XElement("ForeignCredit", p.wCreditAmtForeign),
                                                new XElement("ForeignCredit_Diff", p.wCreditAmtForeignDiff),
                                                new XElement("FreezeCredit", p.wFreezeAmt),
                                                new XElement("MaxOverdueDay", p.wMaxOverdueDay),
                                                new XElement("TotalOverdueIOU", p.wTotOverdueAmt),
                                                new XElement("BookChip", p.wChip_B),
                                                new XElement("RollingLastMonth", p.wRollingPrevious1Month),
                                                new XElement("WinlossLastMonth", p.wWinlossPrevious1Month),
                                                new XElement("CompWinlossRatioLastMonth", p.wCompWinLossRatioPrevious1Month),
                                                new XElement("RollingThisMonth", p.wRollingThisMonth),
                                                new XElement("WinlossThisMonth", p.wWinlossThisMonth),
                                                new XElement("CompWinlossRatioThisMonth", p.wCompWinLossRatioThisMonth),
                                                new XElement("CheckInPast1Month", p.wCheckInCntPrevious1Month),
                                                new XElement("CheckInPastThisMonth", p.wCheckInCntThisMonth),
                                                new XElement("LastCheckInDate", p.wLastCheckInDateTime),
                                                new XElement("CashReturnIOUCount", p.wCashIOUOutCnt),
                                                new XElement("TotalCashReturnIOU", p.wCashIOUOutAmt),
                                                new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                                new XElement("FollowMktAssissant", p.wFollowMktAssistant),
                                                new XElement("RelativesEmployedbySuncity", p.wIsEmployed)
                                                ));
                    }
                }
            }
        }

        // C7 戶口額度變化及數量
        private void GetAgentHasCreditSummary() {
            if (string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("AgentHasCreditSummary", 0, null, null, null, __yearMth, "", "", 0, __page);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("AgentCode", p.wAgentCode),
                                                new XElement("AgentName", p.wAgentCName),
                                                new XElement("TelNo", p.wTel),
                                                new XElement("Province", p.wProvince),
                                                new XElement("LineGroup", p.wShareGrp),
                                                new XElement("AccountType", p.wAccountType),
                                                new XElement("Capital", p.wCapitalAmt),
                                                new XElement("Capital_Diff", p.wCapitalAmtDiff),
                                                new XElement("MonthlyInterest", p.wMthInterestAmt),
                                                new XElement("MonthlyInterest_Diff", p.wMthInterestAmtDiff),
                                                new XElement("CasinoCredit", p.wMasterCasinoCreditAmt),
                                                new XElement("CasinoCredit_Diff", p.wMasterCasinoCreditAmtDiff),
                                                new XElement("Credit", p.wCreditAmt),
                                                new XElement("Credit_Diff", p.wCreditAmtDiff),
                                                new XElement("UCredit", p.wCreditCapitalAmt),
                                                new XElement("UCredit_Diff", p.wCreditCapitalAmtDiff),
                                                new XElement("CashLoan", p.wCashLoanAmt),
                                                new XElement("CashLoan_Diff", p.wCashLoanAmtDiff),
                                                new XElement("OperateCredit", p.wCreditAmtYellow),
                                                new XElement("OperateCredit_Diff", p.wCreditAmtYellowDiff),
                                                new XElement("ForeignCredit", p.wCreditAmtForeign),
                                                new XElement("ForeignCredit_Diff", p.wCreditAmtForeignDiff),
                                                new XElement("FreezeCredit", p.wFreezeAmt),
                                                new XElement("CreditType", p.wCreditType),
                                                new XElement("CreditNewCount", p.wNewCrQty),
                                                new XElement("CreditIncreaseCount", p.wAddCrQty),
                                                new XElement("CreditDecreaseCount", p.wLessCrQty),
                                                new XElement("CreditPauseMCount", p.wMPauseQty),
                                                new XElement("MaxOverdueDay", p.wMaxOverdueDay),
                                                new XElement("TotalOverdueIOU", p.wTotOverdueAmt),
                                                new XElement("BookChip", p.wChip_B),
                                                new XElement("WinLoss", p.wWinLoss),
                                                new XElement("Rolling", p.wRolling),
                                                new XElement("RollingDownLevel", p.wRollingDnLvl),
                                                new XElement("RollingTotal", p.wRollingTotal),
                                                new XElement("CompanyWinLossRatio", p.wCompWinLossRatio),
                                                new XElement("CashReturnIOUCount", p.wCashIOUOutCnt),
                                                new XElement("TotalCashReturnIOU", p.wCashIOUOutAmt),
                                                new XElement("RollingPast3Months", p.wRollingPast3Month),
                                                new XElement("RollingThisMonth", p.wRollingThisMonth),
                                                new XElement("RollingAvgPast3Months", p.wRollingAvgPast3Mth),
                                                new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                                new XElement("FollowMktAssissant", p.wFollowMktAssistant),
                                                new XElement("RelativesEmployedbySuncity", p.wIsEmployed)
                                                ));
                    }
                }
            }
        }

        // C8 信貸戶口有太陽城內其他戶口批額及簽帳名單
        private void GetAgentLikeAccountRolling() {
            if (string.IsNullOrEmpty(__yearMth) || (string.IsNullOrEmpty(__agentCode))) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                __agentCodeIn = "";
                List<GetAgentByCodeResult> _mAgent = _webApiInfo.GetAgentByCode(new GetAgentByCodeRt() { pAgentCode = __agentCode, pLineGrp = "" }, ref __errMsg);
                if (_mAgent.Any()) {
                    __agentCodeIn = _mAgent.FirstOrDefault().wAgentCodeIn;
                    List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("AgentLikeAccountRolling", 0, __agentCodeIn, null, null, __yearMth, "", "", 0, __page);
                    if (_result.Count == 0) {
                        __responseXml = new XElement("result",
                                            new XElement("Code", __errCode),
                                            new XElement("Msg", "No Record"),
                                            new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                    } else {
                        if (__errCode == 0) {
                            __responseXml = new XElement("result",
                                            new XElement("Code", __errCode),
                                            new XElement("Msg", "Success"),
                                            new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                            new XElement("Count", _result.Count),
                                            from p in _result
                                            select new XElement("Data",
                                                    new XElement("AgentCode", p.wAgentCode),
                                                    new XElement("AgentName", p.wAgentCName),
                                                    new XElement("TelNo", p.wTel),
                                                    new XElement("Province", p.wProvince),
                                                    new XElement("LineGroup", p.wShareGrp),
                                                    new XElement("AgentType", p.wAgentType),
                                                    new XElement("LevelType", p.wLevelType),
                                                    new XElement("AccountType", p.wAccountType),
                                                    new XElement("Capital", p.wCapitalAmt),
                                                    new XElement("Capital_Diff", p.wCapitalAmtDiff),
                                                    new XElement("MonthlyInterest", p.wMthInterestAmt),
                                                    new XElement("MonthlyInterest_Diff", p.wMthInterestAmtDiff),
                                                    new XElement("CasinoCredit", p.wMasterCasinoCreditAmt),
                                                    new XElement("CasinoCredit_Diff", p.wMasterCasinoCreditAmtDiff),
                                                    new XElement("Credit", p.wCreditAmt),
                                                    new XElement("Credit_Diff", p.wCreditAmtDiff),
                                                    new XElement("UCredit", p.wCreditCapitalAmt),
                                                    new XElement("UCredit_Diff", p.wCreditCapitalAmtDiff),
                                                    new XElement("CashLoan", p.wCashLoanAmt),
                                                    new XElement("CashLoan_Diff", p.wCashLoanAmtDiff),
                                                    new XElement("OperateCredit", p.wCreditAmtYellow),
                                                    new XElement("OperateCredit_Diff", p.wCreditAmtYellowDiff),
                                                    new XElement("ForeignCredit", p.wCreditAmtForeign),
                                                    new XElement("ForeignCredit_Diff", p.wCreditAmtForeignDiff),
                                                    new XElement("FreezeCredit", p.wFreezeAmt),
                                                    new XElement("RollingPast3Month", p.wRollingPrevious3Month),
                                                    new XElement("WinlossPast3Month", p.wWinlossPrevious3Month),
                                                    new XElement("CompWinlossRatioPast3Month", p.wCompWinLossRatioPrevious3Month),
                                                    new XElement("RollingPast2Month", p.wRollingPrevious2Month),
                                                    new XElement("WinlossPast2Month", p.wWinlossPrevious2Month),
                                                    new XElement("CompWinlossRatioPast2Month", p.wCompWinLossRatioPrevious2Month),
                                                    new XElement("RollingLastMonth", p.wRollingPrevious1Month),
                                                    new XElement("WinlossLastMonth", p.wWinlossPrevious1Month),
                                                    new XElement("CompWinlossRatioLastMonth", p.wCompWinLossRatioPrevious1Month),
                                                    new XElement("RollingThisMonth", p.wRollingThisMonth),
                                                    new XElement("WinlossThisMonth", p.wWinlossThisMonth),
                                                    new XElement("CompWinlossRatioThisMonth", p.wCompWinLossRatioThisMonth),
                                                    new XElement("CheckInPast3Month", p.wCheckInCntPrevious3Month),
                                                    new XElement("CheckInPast2Month", p.wCheckInCntPrevious2Month),
                                                    new XElement("CheckInPast1Month", p.wCheckInCntPrevious1Month),
                                                    new XElement("CheckInPastThisMonth", p.wCheckInCntThisMonth),
                                                    new XElement("LastCheckInDate", p.wLastCheckInDateTime),
                                                    new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                                    new XElement("FollowMktAssissant", p.wFollowMktAssistant),
                                                    new XElement("Remark", p.wRemark)
                                                    ));
                        }
                    }
                } else {
                    __errCode = 2;
                    __responseXml = new XElement("result",
                    new XElement("Code", __errCode),
                    new XElement("Msg", "Agent not exists."),
                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                }
            }
        }

        // NC1 無批額戶口入場總表
        private void GetAgentNoCreditSummary() {
            if (string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("AgentNoCreditSummary", 0, null, null, null, __yearMth, "", "", 0, __page);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("AgentCode", p.wAgentCode),
                                                new XElement("AgentName", p.wAgentCName),
                                                new XElement("TelNo", p.wTel),
                                                new XElement("Province", p.wProvince),
                                                new XElement("LineGroup", p.wShareGrp),
                                                new XElement("AgentType", p.wAgentType),
                                                new XElement("LevelType", p.wLevelType),
                                                new XElement("AccountType", p.wAccountType),
                                                new XElement("Capital", p.wCapitalAmt),
                                                new XElement("Capital_Diff", p.wCapitalAmtDiff),
                                                new XElement("MonthlyInterest", p.wMthInterestAmt),
                                                new XElement("MonthlyInterest_Diff", p.wMthInterestAmtDiff),
                                                new XElement("CasinoCredit", p.wMasterCasinoCreditAmt),
                                                new XElement("CasinoCredit_Diff", p.wMasterCasinoCreditAmtDiff),
                                                new XElement("Credit", p.wCreditAmt),
                                                new XElement("Credit_Diff", p.wCreditAmtDiff),
                                                new XElement("UCredit", p.wCreditCapitalAmt),
                                                new XElement("UCredit_Diff", p.wCreditCapitalAmtDiff),
                                                new XElement("CashLoan", p.wCashLoanAmt),
                                                new XElement("CashLoan_Diff", p.wCashLoanAmtDiff),
                                                new XElement("OperateCredit", p.wCreditAmtYellow),
                                                new XElement("OperateCredit_Diff", p.wCreditAmtYellowDiff),
                                                new XElement("ForeignCredit", p.wCreditAmtForeign),
                                                new XElement("ForeignCredit_Diff", p.wCreditAmtForeignDiff),
                                                new XElement("FreezeCredit", p.wFreezeAmt),
                                                new XElement("RollingPast3Month", p.wRollingPrevious3Month),
                                                new XElement("WinlossPast3Month", p.wWinlossPrevious3Month),
                                                new XElement("CompWinlossRatioPast3Month", p.wCompWinLossRatioPrevious3Month),
                                                new XElement("RollingPast2Month", p.wRollingPrevious2Month),
                                                new XElement("WinlossPast2Month", p.wWinlossPrevious2Month),
                                                new XElement("CompWinlossRatioPast2Month", p.wCompWinLossRatioPrevious2Month),
                                                new XElement("RollingLastMonth", p.wRollingPrevious1Month),
                                                new XElement("WinlossLastMonth", p.wWinlossPrevious1Month),
                                                new XElement("CompWinlossRatioLastMonth", p.wCompWinLossRatioPrevious1Month),
                                                new XElement("RollingThisMonth", p.wRollingThisMonth),
                                                new XElement("WinlossThisMonth", p.wWinlossThisMonth),
                                                new XElement("CompWinlossRatioThisMonth", p.wCompWinLossRatioThisMonth),
                                                new XElement("GameTime", p.wGameTime),
                                                new XElement("CheckInCapital", p.wCapitalCheckIn),
                                                new XElement("TopCheckInCapital", p.wCapitalMax),
                                                new XElement("CheckInCapitalAvg", p.wCapitalAvg),
                                                new XElement("CheckInPast3Month", p.wCheckInCntPrevious3Month),
                                                new XElement("CheckInPast2Month", p.wCheckInCntPrevious2Month),
                                                new XElement("CheckInPast1Month", p.wCheckInCntPrevious1Month),
                                                new XElement("CheckInPastThisMonth", p.wCheckInCntThisMonth),
                                                new XElement("LastCheckInDate", p.wLastCheckInDateTime),
                                                new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                                new XElement("FollowMktAssissant", p.wFollowMktAssistant),
                                                new XElement("RelativesEmployedbySuncity", p.wIsEmployed)
                                                ));
                    }
                }
            }
        }

        // NC2 - 月息出碼無批額
        private void GetAgentNoCreditHasInterestHasRolling() {
            if (string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("AgentNoCreditHasInterestHasRolling", 0, null, null, null, __yearMth, "", "", 0, __page);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("AgentCode", p.wAgentCode),
                                                new XElement("AgentName", p.wAgentCName),
                                                new XElement("TelNo", p.wTel),
                                                new XElement("Province", p.wProvince),
                                                new XElement("LineGroup", p.wShareGrp),
                                                new XElement("AgentType", p.wAgentType),
                                                new XElement("LevelType", p.wLevelType),
                                                new XElement("MonthlyInterest", p.wMthInterestAmt),
                                                new XElement("MonthlyInterest_Diff", p.wMthInterestAmtDiff),
                                                new XElement("CashLoan", p.wCashLoanAmt),
                                                new XElement("CashLoan_Diff", p.wCashLoanAmtDiff),
                                                new XElement("RollingPast3Month", p.wRollingPrevious3Month),
                                                new XElement("WinlossPast3Month", p.wWinlossPrevious3Month),
                                                new XElement("CompWinlossRatioPast3Month", p.wCompWinLossRatioPrevious3Month),
                                                new XElement("RollingAvgPast3Months", p.wRollingAvgPast3Mth),
                                                new XElement("RollingPast2Month", p.wRollingPrevious2Month),
                                                new XElement("WinlossPast2Month", p.wWinlossPrevious2Month),
                                                new XElement("CompWinlossRatioPast2Month", p.wCompWinLossRatioPrevious2Month),
                                                new XElement("RollingLastMonth", p.wRollingPrevious1Month),
                                                new XElement("WinlossLastMonth", p.wWinlossPrevious1Month),
                                                new XElement("CompWinlossRatioLastMonth", p.wCompWinLossRatioPrevious1Month),
                                                new XElement("RollingThisMonth", p.wRollingThisMonth),
                                                new XElement("WinlossThisMonth", p.wWinlossThisMonth),
                                                new XElement("CompWinlossRatioThisMonth", p.wCompWinLossRatioThisMonth),
                                                new XElement("TopCheckInCapital", p.wCapitalMax),
                                                new XElement("CheckInCapitalAvg", p.wCapitalAvg),
                                                new XElement("CheckInCapital", p.wCapitalCheckIn),
                                                new XElement("CheckInPast3Month", p.wCheckInCntPrevious3Month),
                                                new XElement("CheckInPast2Month", p.wCheckInCntPrevious2Month),
                                                new XElement("CheckInPast1Month", p.wCheckInCntPrevious1Month),
                                                new XElement("CheckInPastThisMonth", p.wCheckInCntThisMonth),
                                                new XElement("LastCheckInDate", p.wLastCheckInDateTime),
                                                new XElement("Remark", p.wRemark),
                                                new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                                new XElement("FollowMktAssissant", p.wFollowMktAssistant),
                                                new XElement("RelativesEmployedbySuncity", p.wIsEmployed),
                                                new XElement("MonthlyInterestMonthCount", 0),
                                                new XElement("TotalMonthlyInterest", 0)
                                                ));
                    }
                }
            }
        }

        // NC3 高額入場無批額名單
        private void GetAgentNoCreditHighCapital() {
            if (__fDate == DateTime.MinValue || __tDate == DateTime.MinValue || (__amount <= 0) || !__hasAmount) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("AgentNoCreditHighCapital", 0, null, __fDate, __tDate, null, "", "", __amount, __page);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("AgentCode", p.wAgentCode),
                                                new XElement("AgentName", p.wAgentCName),
                                                new XElement("TelNo", p.wTel),
                                                new XElement("Province", p.wProvince),
                                                new XElement("LineGroup", p.wShareGrp),
                                                new XElement("AgentType", p.wAgentType),
                                                new XElement("LevelType", p.wLevelType),
                                                new XElement("RollingPast3Month", p.wRollingPrevious3Month),
                                                new XElement("WinlossPast3Month", p.wWinlossPrevious3Month),
                                                new XElement("CompWinlossRatioPast3Month", p.wCompWinLossRatioPrevious3Month),
                                                new XElement("RollingPast2Month", p.wRollingPrevious2Month),
                                                new XElement("WinlossPast2Month", p.wWinlossPrevious2Month),
                                                new XElement("CompWinlossRatioPast2Month", p.wCompWinLossRatioPrevious2Month),
                                                new XElement("RollingLastMonth", p.wRollingPrevious1Month),
                                                new XElement("WinlossLastMonth", p.wWinlossPrevious1Month),
                                                new XElement("CompWinlossRatioLastMonth", p.wCompWinLossRatioPrevious1Month),
                                                new XElement("RollingThisMonth", p.wRollingThisMonth),
                                                new XElement("WinlossThisMonth", p.wWinlossThisMonth),
                                                new XElement("CompWinlossRatioThisMonth", p.wCompWinLossRatioThisMonth),
                                                new XElement("TopCheckInCapital", p.wCapitalMax),
                                                new XElement("CheckInCapitalAvg", p.wCapitalAvg),
                                                new XElement("CheckInPast3Month", p.wCheckInCntPrevious3Month),
                                                new XElement("CheckInPast2Month", p.wCheckInCntPrevious2Month),
                                                new XElement("CheckInPast1Month", p.wCheckInCntPrevious1Month),
                                                new XElement("CheckInPastThisMonth", p.wCheckInCntThisMonth),
                                                new XElement("LastCheckInDate", p.wLastCheckInDateTime),
                                                new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                                new XElement("FollowMktAssissant", p.wFollowMktAssistant),
                                                new XElement("Remark", p.wRemark),
                                                new XElement("RelativesEmployedbySuncity", p.wIsEmployed)
                                                ));
                    }
                }
            }
        }

        // NC4 無批額轉碼過億
        private void GetAgentNoCreditRollingOver10M() {
            if (string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("AgentNoCreditRollingOver10M", 0, null, null, null, __yearMth, "", "", 0, __page);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("AgentCode", p.wAgentCode),
                                                new XElement("AgentName", p.wAgentCName),
                                                new XElement("TelNo", p.wTel),
                                                new XElement("Province", p.wProvince),
                                                new XElement("AccountType", p.wAccountType),
                                                new XElement("AgentType", p.wAgentType),
                                                new XElement("LevelType", p.wLevelType),
                                                new XElement("Capital", p.wCapitalAmt),
                                                new XElement("Capital_Diff", p.wCapitalAmtDiff),
                                                new XElement("MonthlyInterest", p.wMthInterestAmt),
                                                new XElement("MonthlyInterest_Diff", p.wMthInterestAmtDiff),
                                                new XElement("CasinoCredit", p.wMasterCasinoCreditAmt),
                                                new XElement("CasinoCredit_Diff", p.wMasterCasinoCreditAmtDiff),
                                                new XElement("Credit", p.wCreditAmt),
                                                new XElement("Credit_Diff", p.wCreditAmtDiff),
                                                new XElement("UCredit", p.wCreditCapitalAmt),
                                                new XElement("UCredit_Diff", p.wCreditCapitalAmtDiff),
                                                new XElement("CashLoan", p.wCashLoanAmt),
                                                new XElement("CashLoan_Diff", p.wCashLoanAmtDiff),
                                                new XElement("OperateCredit", p.wCreditAmtYellow),
                                                new XElement("OperateCredit_Diff", p.wCreditAmtYellowDiff),
                                                new XElement("ForeignCredit", p.wCreditAmtForeign),
                                                new XElement("ForeignCredit_Diff", p.wCreditAmtForeignDiff),
                                                new XElement("FreezeCredit", p.wFreezeAmt),
                                                new XElement("RollingPast3Month", p.wRollingPrevious3Month),
                                                new XElement("WinlossPast3Month", p.wWinlossPrevious3Month),
                                                new XElement("CompWinlossRatioPast3Month", p.wCompWinLossRatioPrevious3Month),
                                                new XElement("RollingPast2Month", p.wRollingPrevious2Month),
                                                new XElement("WinlossPast2Month", p.wWinlossPrevious2Month),
                                                new XElement("CompWinlossRatioPast2Month", p.wCompWinLossRatioPrevious2Month),
                                                new XElement("RollingLastMonth", p.wRollingPrevious1Month),
                                                new XElement("WinlossLastMonth", p.wWinlossPrevious1Month),
                                                new XElement("CompWinlossRatioLastMonth", p.wCompWinLossRatioPrevious1Month),
                                                new XElement("RollingThisMonth", p.wRollingThisMonth),
                                                new XElement("WinlossThisMonth", p.wWinlossThisMonth),
                                                new XElement("CompWinlossRatioThisMonth", p.wCompWinLossRatioThisMonth),
                                                new XElement("TopCheckInCapital", p.wCapitalMax),
                                                new XElement("CheckInCapitalAvg", p.wCapitalAvg),
                                                new XElement("CheckInPast3Month", p.wCheckInCntPrevious3Month),
                                                new XElement("CheckInPast2Month", p.wCheckInCntPrevious2Month),
                                                new XElement("CheckInPast1Month", p.wCheckInCntPrevious1Month),
                                                new XElement("CheckInPastThisMonth", p.wCheckInCntThisMonth),
                                                new XElement("RollingAvgPast3Months", p.wRollingAvgPast3Mth),
                                                new XElement("LastCheckInDate", p.wLastCheckInDateTime),
                                                new XElement("UpLevelAgentInfo", p.wUpLvlAgentCName),
                                                new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                                new XElement("FollowMktAssissant", p.wFollowMktAssistant),
                                                new XElement("Remark", p.wRemark),
                                                new XElement("RelativesEmployedbySuncity", p.wIsEmployed)
                                                ));
                    }
                }
            }
        }

        // NC5 月新開戶轉碼
        private void GetAgentNoCreditRollingRanking() {
            if (string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("AgentNoCreditRollingRanking", 0, null, null, null, __yearMth, "", "", 0, __page);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("AgentCode", p.wAgentCode),
                                                new XElement("AgentName", p.wAgentCName),
                                                new XElement("TelNo", p.wTel),
                                                new XElement("Province", p.wProvince),
                                                new XElement("AgentType", p.wAgentType),
                                                new XElement("LevelType", p.wLevelType),
                                                new XElement("MonthlyInterest", p.wMthInterestAmt),
                                                new XElement("MonthlyInterest_Diff", p.wMthInterestAmtDiff),
                                                new XElement("CashLoan", p.wCashLoanAmt),
                                                new XElement("CashLoan_Diff", p.wCashLoanAmtDiff),
                                                new XElement("TopCheckInCapital", p.wCapitalMax),
                                                new XElement("RollingPast3Month", p.wRollingPrevious3Month),
                                                new XElement("WinlossPast3Month", p.wWinlossPrevious3Month),
                                                new XElement("CompWinlossRatioPast3Month", p.wCompWinLossRatioPrevious3Month),
                                                new XElement("RollingAvgPast3Months", p.wRollingAvgPast3Mth),
                                                new XElement("RollingPast2Month", p.wRollingPrevious2Month),
                                                new XElement("WinlossPast2Month", p.wWinlossPrevious2Month),
                                                new XElement("CompWinlossRatioPast2Month", p.wCompWinLossRatioPrevious2Month),
                                                new XElement("RollingLastMonth", p.wRollingPrevious1Month),
                                                new XElement("WinlossLastMonth", p.wWinlossPrevious1Month),
                                                new XElement("CompWinlossRatioLastMonth", p.wCompWinLossRatioPrevious1Month),
                                                new XElement("RollingThisMonth", p.wRollingThisMonth),
                                                new XElement("WinlossThisMonth", p.wWinlossThisMonth),
                                                new XElement("CompWinlossRatioThisMonth", p.wCompWinLossRatioThisMonth),
                                                new XElement("CheckInCapitalAvg", p.wCapitalAvg),
                                                new XElement("CheckInPast3Month", p.wCheckInCntPrevious3Month),
                                                new XElement("CheckInPast2Month", p.wCheckInCntPrevious2Month),
                                                new XElement("CheckInPast1Month", p.wCheckInCntPrevious1Month),
                                                new XElement("CheckInPastThisMonth", p.wCheckInCntThisMonth),
                                                new XElement("LastCheckInDate", p.wLastCheckInDateTime),
                                                new XElement("BookChip", p.wChip_B),
                                                new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                                new XElement("FollowMktAssissant", p.wFollowMktAssistant),
                                                new XElement("Remark", p.wRemark)
                                                ));
                    }
                }
            }
        }

        // J2 批M首月轉碼
        private void GetAgentRollingUpDown() {
            if (string.IsNullOrEmpty(__year) || string.IsNullOrEmpty(__season)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("AgentRollingUpDown", 0, null, null, null, null, __year, __season, 0, __page);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("AgentCode", p.wAgentCode),
                                                new XElement("AgentName", p.wAgentCName),
                                                new XElement("TelNo", p.wTel),
                                                new XElement("Province", p.wProvince),
                                                new XElement("AccountType", p.wAccountType),
                                                new XElement("AgentType", p.wAgentType),
                                                new XElement("LevelType", p.wLevelType),
                                                new XElement("Capital", p.wCapitalAmt),
                                                new XElement("Capital_Diff", p.wCapitalAmtDiff),
                                                new XElement("MonthlyInterest", p.wMthInterestAmt),
                                                new XElement("MonthlyInterest_Diff", p.wMthInterestAmtDiff),
                                                new XElement("CasinoCredit", p.wMasterCasinoCreditAmt),
                                                new XElement("CasinoCredit_Diff", p.wMasterCasinoCreditAmtDiff),
                                                new XElement("Credit", p.wCreditAmt),
                                                new XElement("Credit_Diff", p.wCreditAmtDiff),
                                                new XElement("UCredit", p.wCreditCapitalAmt),
                                                new XElement("UCredit_Diff", p.wCreditCapitalAmtDiff),
                                                new XElement("CashLoan", p.wCashLoanAmt),
                                                new XElement("CashLoan_Diff", p.wCashLoanAmtDiff),
                                                new XElement("OperateCredit", p.wCreditAmtYellow),
                                                new XElement("OperateCredit_Diff", p.wCreditAmtYellowDiff),
                                                new XElement("ForeignCredit", p.wCreditAmtForeign),
                                                new XElement("ForeignCredit_Diff", p.wCreditAmtForeignDiff),
                                                new XElement("FreezeCredit", p.wFreezeAmt),
                                                new XElement("RollingPast2Month", p.wRollingPrevious2Month),
                                                new XElement("WinlossPast2Month", p.wWinlossPrevious2Month),
                                                new XElement("CompWinlossRatioPast2Month", p.wCompWinLossRatioPrevious2Month),
                                                new XElement("RollingLastMonth", p.wRollingPrevious1Month),
                                                new XElement("WinlossLastMonth", p.wWinlossPrevious1Month),
                                                new XElement("CompWinlossRatioLastMonth", p.wCompWinLossRatioPrevious1Month),
                                                new XElement("RollingThisMonth", p.wRollingThisMonth),
                                                new XElement("WinlossThisMonth", p.wWinlossThisMonth),
                                                new XElement("CompWinlossRatioThisMonth", p.wCompWinLossRatioThisMonth),
                                                new XElement("CheckInPast1Month", p.wCheckInCntPrevious1Month),
                                                new XElement("CheckInPastThisMonth", p.wCheckInCntThisMonth),
                                                new XElement("LastCheckInDate", p.wLastCheckInDateTime),
                                                new XElement("RollingUpDownRatio", p.wRollingMonthRatio),
                                                new XElement("CashReturnIOUCount", p.wCashIOUOutCnt),
                                                new XElement("TotalCashReturnIOU", p.wCashIOUOutAmt),
                                                new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                                new XElement("FollowMktAssissant", p.wFollowMktAssistant),
                                                new XElement("MaxOverdueDay", p.wMaxOverdueDay),
                                                new XElement("TotalOverdueIOU", p.wTotOverdueAmt),
                                                new XElement("Remark", p.wRemark),
                                                new XElement("RelativesEmployedbySuncity", p.wIsEmployed)
                                                ));
                    }
                }
            }
        }

        // J3 批M首月轉碼
        private void GetAgentOutstandingIOU() {
            if (__fDate == DateTime.MinValue || __tDate == DateTime.MinValue) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("AgentOutstandingIOU", 0, null, __fDate, __tDate, null, "", "", 0, __page);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("AgentCode", p.wAgentCode),
                                                new XElement("AgentName", p.wAgentCName),
                                                new XElement("TelNo", p.wTel),
                                                new XElement("Province", p.wProvince),
                                                new XElement("LineGroup", p.wShareGrp),
                                                new XElement("AgentType", p.wAgentType),
                                                new XElement("LevelType", p.wLevelType),
                                                new XElement("AccountCreateDate", p.wCreateDate),
                                                new XElement("IOUExpireAmount", p.wTotOverdueAmt),
                                                new XElement("IOUPenaltyAmount", p.wIOUPenaltyAmt),
                                                new XElement("Capital", p.wCapitalAmt),
                                                new XElement("Capital_Diff", p.wCapitalAmtDiff),
                                                new XElement("MonthlyInterest", p.wMthInterestAmt),
                                                new XElement("MonthlyInterest_Diff", p.wMthInterestAmtDiff),
                                                new XElement("CasinoCredit", p.wMasterCasinoCreditAmt),
                                                new XElement("CasinoCredit_Diff", p.wMasterCasinoCreditAmtDiff),
                                                new XElement("Credit", p.wCreditAmt),
                                                new XElement("Credit_Diff", p.wCreditAmtDiff),
                                                new XElement("UCredit", p.wCreditCapitalAmt),
                                                new XElement("UCredit_Diff", p.wCreditCapitalAmtDiff),
                                                new XElement("CashLoan", p.wCashLoanAmt),
                                                new XElement("CashLoan_Diff", p.wCashLoanAmtDiff),
                                                new XElement("OperateCredit", p.wCreditAmtYellow),
                                                new XElement("OperateCredit_Diff", p.wCreditAmtYellowDiff),
                                                new XElement("ForeignCredit", p.wCreditAmtForeign),
                                                new XElement("ForeignCredit_Diff", p.wCreditAmtForeignDiff),
                                                new XElement("FreezeCredit", p.wFreezeAmt),
                                                new XElement("RollingPast3Months", p.wRollingPast3Month),
                                                new XElement("WinLoss", p.wWinLoss),
                                                new XElement("CompanyWinLossRatio", p.wCompWinLossRatio),
                                                new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                                new XElement("FollowMktAssissant", p.wFollowMktAssistant),
                                                new XElement("Remark", p.wRemark),
                                                new XElement("RelativesEmployedbySuncity", p.wIsEmployed)
                                                ));
                    }
                }
            }
        }

        // J8 批M首月轉碼
        private void GetAgentFirstMarkerRolling() {
            if (string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("AgentFirstMarkerRolling", 0, null, null, null, __yearMth, "", "", 0, __page);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("AgentCode", p.wAgentCode),
                                                new XElement("AgentName", p.wAgentCName),
                                                new XElement("TelNo", p.wTel),
                                                new XElement("Province", p.wProvince),
                                                new XElement("LineGroup", p.wShareGrp),
                                                new XElement("AgentType", p.wAgentType),
                                                new XElement("LevelType", p.wLevelType),
                                                new XElement("FirstIOUDate", p.wCapital1stCheckIn),
                                                new XElement("Capital", p.wCapitalAmt),
                                                new XElement("Capital_Diff", p.wCapitalAmtDiff),
                                                new XElement("MonthlyInterest", p.wMthInterestAmt),
                                                new XElement("MonthlyInterest_Diff", p.wMthInterestAmtDiff),
                                                new XElement("CasinoCredit", p.wMasterCasinoCreditAmt),
                                                new XElement("CasinoCredit_Diff", p.wMasterCasinoCreditAmtDiff),
                                                new XElement("Credit", p.wCreditAmt),
                                                new XElement("Credit_Diff", p.wCreditAmtDiff),
                                                new XElement("UCredit", p.wCreditCapitalAmt),
                                                new XElement("UCredit_Diff", p.wCreditCapitalAmtDiff),
                                                new XElement("CashLoan", p.wCashLoanAmt),
                                                new XElement("CashLoan_Diff", p.wCashLoanAmtDiff),
                                                new XElement("OperateCredit", p.wCreditAmtYellow),
                                                new XElement("OperateCredit_Diff", p.wCreditAmtYellowDiff),
                                                new XElement("ForeignCredit", p.wCreditAmtForeign),
                                                new XElement("ForeignCredit_Diff", p.wCreditAmtForeignDiff),
                                                new XElement("FreezeCredit", p.wFreezeAmt),
                                                new XElement("RollingPast3Month", p.wRollingPrevious3Month),
                                                new XElement("WinlossPast3Month", p.wWinlossPrevious3Month),
                                                new XElement("CompWinlossRatioPast3Month", p.wCompWinLossRatioPrevious3Month),
                                                new XElement("RollingAvgPast3Months", p.wRollingAvgPast3Mth),
                                                new XElement("RollingPast2Month", p.wRollingPrevious2Month),
                                                new XElement("WinlossPast2Month", p.wWinlossPrevious2Month),
                                                new XElement("CompWinlossRatioPast2Month", p.wCompWinLossRatioPrevious2Month),
                                                new XElement("RollingLastMonth", p.wRollingPrevious1Month),
                                                new XElement("WinlossLastMonth", p.wWinlossPrevious1Month),
                                                new XElement("CompWinlossRatioLastMonth", p.wCompWinLossRatioPrevious1Month),
                                                new XElement("RollingThisMonth", p.wRollingThisMonth),
                                                new XElement("WinlossThisMonth", p.wWinlossThisMonth),
                                                new XElement("CompWinlossRatioThisMonth", p.wCompWinLossRatioThisMonth),
                                                new XElement("CheckInPast1Month", p.wCheckInCntPrevious1Month),
                                                new XElement("CheckInPastThisMonth", p.wCheckInCntThisMonth),
                                                new XElement("LastCheckInDate", p.wLastCheckInDateTime),
                                                new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                                new XElement("FollowMktAssissant", p.wFollowMktAssistant),
                                                new XElement("Remark", p.wRemark),
                                                new XElement("RelativesEmployedbySuncity", p.wIsEmployed)
                                                ));
                    }
                }
            }
        }

        // J10 每周私營報表
        private void GetAgentOperateExternal() {
            if (__fDate == DateTime.MinValue || __tDate == DateTime.MinValue) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("AgentOperateExternal", 0, null, __fDate, __tDate, null, "", "", 0, __page);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("AgentCode", p.wAgentCode),
                                                new XElement("AgentName", p.wAgentCName),
                                                new XElement("TelNo", p.wTel),
                                                new XElement("Province", p.wProvince),
                                                new XElement("LineGroup", p.wShareGrp),
                                                new XElement("AgentType", p.wAgentType),
                                                new XElement("WinLoss", p.wWinLoss),
                                                new XElement("Rolling", p.wRolling),
                                                new XElement("CheckInDate", p.wCapital1stCheckIn),
                                                new XElement("CheckInCount", p.wCheckInCnt),
                                                new XElement("Remark", p.wRemark)
                                                ));
                    }
                }
            }
        }

        // J12 累積每月轉碼破紀錄名單
        private void GetAgentRollingNewRecord() {
            if (string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("AgentRollingNewRecord", 0, null, null, null, __yearMth, "", "", 0, __page);
                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "No Record"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("AgentCode", p.wAgentCode),
                                                new XElement("AgentName", p.wAgentCName),
                                                new XElement("TelNo", p.wTel),
                                                new XElement("Province", p.wProvince),
                                                new XElement("LineGroup", p.wShareGrp),
                                                new XElement("AgentType", p.wAgentType),
                                                new XElement("LevelType", p.wLevelType),
                                                //new XElement("FirstIOUDate", p.wCapital1stCheckIn),
                                                new XElement("Capital", p.wCapitalAmt),
                                                new XElement("Capital_Diff", p.wCapitalAmtDiff),
                                                new XElement("MonthlyInterest", p.wMthInterestAmt),
                                                new XElement("MonthlyInterest_Diff", p.wMthInterestAmtDiff),
                                                new XElement("CasinoCredit", p.wMasterCasinoCreditAmt),
                                                new XElement("CasinoCredit_Diff", p.wMasterCasinoCreditAmtDiff),
                                                new XElement("Credit", p.wCreditAmt),
                                                new XElement("Credit_Diff", p.wCreditAmtDiff),
                                                new XElement("UCredit", p.wCreditCapitalAmt),
                                                new XElement("UCredit_Diff", p.wCreditCapitalAmtDiff),
                                                new XElement("CashLoan", p.wCashLoanAmt),
                                                new XElement("CashLoan_Diff", p.wCashLoanAmtDiff),
                                                new XElement("OperateCredit", p.wCreditAmtYellow),
                                                new XElement("OperateCredit_Diff", p.wCreditAmtYellowDiff),
                                                new XElement("ForeignCredit", p.wCreditAmtForeign),
                                                new XElement("ForeignCredit_Diff", p.wCreditAmtForeignDiff),
                                                new XElement("FreezeCredit", p.wFreezeAmt),
                                                new XElement("RollingLastMonth", p.wRollingPrevious1Month),
                                                new XElement("WinlossLastMonth", p.wWinlossPrevious1Month),
                                                new XElement("CompWinlossRatioLastMonth", p.wCompWinLossRatioPrevious1Month),
                                                new XElement("RollingThisMonth", p.wRollingThisMonth),
                                                new XElement("WinlossThisMonth", p.wWinlossThisMonth),
                                                new XElement("CompWinlossRatioThisMonth", p.wCompWinLossRatioThisMonth),
                                                new XElement("CheckInPast1Month", p.wCheckInCntPrevious1Month),
                                                new XElement("CheckInPastThisMonth", p.wCheckInCntThisMonth),
                                                new XElement("LastCheckInDate", p.wLastCheckInDateTime),
                                                new XElement("RollingIncreaseRatio", p.wRollingMaxRatio),
                                                new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                                new XElement("FollowMktAssissant", p.wFollowMktAssistant)
                                                ));
                    }
                }
            }
        }

        // J1, J4, J5, J6, J9, J11
        private void GetAgentSingleInfo() {
            if (__fDate == DateTime.MinValue || __tDate == DateTime.MinValue || (string.IsNullOrEmpty(__agentCode))) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                __agentCodeIn = "";
                List<GetAgentByCodeResult> _mAgent = _webApiInfo.GetAgentByCode(new GetAgentByCodeRt() { pAgentCode = __agentCode, pLineGrp = "" }, ref __errMsg);
                if (_mAgent.Any()) {
                    __agentCodeIn = _mAgent.FirstOrDefault().wAgentCodeIn;
                    List<GetRptCRM30Result> _result = _webApiInfo.GetCRM30Report("AgentSingleInfo", 0, __agentCodeIn, __fDate, __tDate, null, "", "", 0, __page);
                    if (_result.Count == 0) {
                        __responseXml = new XElement("result",
                                            new XElement("Code", __errCode),
                                            new XElement("Msg", "No Record"),
                                            new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                    } else {
                        if (__errCode == 0) {
                            __responseXml = new XElement("result",
                                            new XElement("Code", __errCode),
                                            new XElement("Msg", "Success"),
                                            new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                            new XElement("Count", _result.Count),
                                            from p in _result
                                            select new XElement("Data",
                                                    new XElement("AgentCode", p.wAgentCode),
                                                    new XElement("AgentName", p.wAgentCName),
                                                    new XElement("TelNo", p.wTel),
                                                    new XElement("Province", p.wProvince),
                                                    new XElement("LineGroup", p.wShareGrp),
                                                    new XElement("AgentType", p.wAgentType),
                                                    new XElement("LevelType", p.wLevelType),
                                                    //new XElement("FirstIOUDate", p.wCapital1stCheckIn),
                                                    new XElement("Capital", p.wCapitalAmt),
                                                    new XElement("Capital_Diff", p.wCapitalAmtDiff),
                                                    new XElement("MonthlyInterest", p.wMthInterestAmt),
                                                    new XElement("MonthlyInterest_Diff", p.wMthInterestAmtDiff),
                                                    new XElement("CasinoCredit", p.wMasterCasinoCreditAmt),
                                                    new XElement("CasinoCredit_Diff", p.wMasterCasinoCreditAmtDiff),
                                                    new XElement("Credit", p.wCreditAmt),
                                                    new XElement("Credit_Diff", p.wCreditAmtDiff),
                                                    new XElement("UCredit", p.wCreditCapitalAmt),
                                                    new XElement("UCredit_Diff", p.wCreditCapitalAmtDiff),
                                                    new XElement("CashLoan", p.wCashLoanAmt),
                                                    new XElement("CashLoan_Diff", p.wCashLoanAmtDiff),
                                                    new XElement("OperateCredit", p.wCreditAmtYellow),
                                                    new XElement("OperateCredit_Diff", p.wCreditAmtYellowDiff),
                                                    new XElement("ForeignCredit", p.wCreditAmtForeign),
                                                    new XElement("ForeignCredit_Diff", p.wCreditAmtForeignDiff),
                                                    new XElement("FreezeCredit", p.wFreezeAmt),
                                                    new XElement("RollingPast3Month", p.wRollingPrevious3Month),
                                                    new XElement("WinlossPast3Month", p.wWinlossPrevious3Month),
                                                    new XElement("CompWinlossRatioPast3Month", p.wCompWinLossRatioPrevious3Month),
                                                    new XElement("RollingPast2Month", p.wRollingPrevious2Month),
                                                    new XElement("WinlossPast2Month", p.wWinlossPrevious2Month),
                                                    new XElement("CompWinlossRatioPast2Month", p.wCompWinLossRatioPrevious2Month),
                                                    new XElement("RollingLastMonth", p.wRollingPrevious1Month),
                                                    new XElement("WinlossLastMonth", p.wWinlossPrevious1Month),
                                                    new XElement("CompWinlossRatioLastMonth", p.wCompWinLossRatioPrevious1Month),
                                                    new XElement("RollingThisMonth", p.wRollingThisMonth),
                                                    new XElement("WinlossThisMonth", p.wWinlossThisMonth),
                                                    new XElement("CompWinlossRatioThisMonth", p.wCompWinLossRatioThisMonth),
                                                    new XElement("CheckInPast3Month", p.wCheckInCntPrevious3Month),
                                                    new XElement("CheckInPast2Month", p.wCheckInCntPrevious2Month),
                                                    new XElement("CheckInPast1Month", p.wCheckInCntPrevious1Month),
                                                    new XElement("CheckInPastThisMonth", p.wCheckInCntThisMonth),
                                                    new XElement("LastCheckInDate", p.wLastCheckInDateTime),
                                                    new XElement("FollowBusAssistant", p.wFollowBusAssistant),
                                                    new XElement("FollowMktAssissant", p.wFollowMktAssistant),
                                                    new XElement("Remark", p.wRemark)
                                                    ));
                        }
                    }
                } else {
                    __errCode = 2;
                    __responseXml = new XElement("result",
                    new XElement("Code", __errCode),
                    new XElement("Msg", "Agent not exists."),
                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                }
            }
        }

        //匯款記錄
        private void GetAgentRemittanceTranPeriod() {
            if (!(String.IsNullOrEmpty(__fmYearMth) && String.IsNullOrEmpty(__toYearMth))) {
                if (String.IsNullOrEmpty(__fmYearMth) || String.IsNullOrEmpty(__toYearMth)) {
                    __errCode = 2;
                    __errMsg = "Invalid parameter(s) provided";
                }
            }

            List<GetAgentRemittanceTranPeriodResult> _result = _webApiInfo.GetAgentRemittanceTranPeriod(
                new GetCRMAgentYearRt() {
                    pAgentCodeIn = string.IsNullOrEmpty(__agentCodeIn) ? "" : __agentCodeIn,
                    pFYearMth = __fmYearMth,
                    pTYearMth = __toYearMth
                }, ref __errMsg);

            if (_result.Count == 0) {
                __responseXml = new XElement("result",
                                new XElement("Code", __errCode),
                                new XElement("Msg", "No Record"),
                                new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
            } else {
                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("date", p.wDate.ToString(ConstantString.STR_DATE)),
                                            new XElement("agentCode", p.wAgentCode),
                                            new XElement("type", p.wType),
                                            new XElement("fmCurrency", p.wFmCurrency),
                                            new XElement("toCurrency", p.wToCurrency),
                                            new XElement("transferredAmt", p.wTransferredAmt)
                                            ));
                }
            }

        }

        //入場人數
        private void GetPlaceAgentCount() {
            if (String.IsNullOrEmpty(__yearMth) || __yearMth.Length != 6) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            }

            if (__compNo == null) __compNo = 0;
            if (__cageCodeIn == null) __cageCodeIn = "";

            List<GetCRMPlaceCntResult> _result = _webApiInfo.GetCRMPlaceCnt(new GetCRMPlaceCntRt() { pCompNo = __compNo, pCageCodeIn = __cageCodeIn, pYearMth = __yearMth }, ref __errMsg);
            if (_result.Count == 0) {
                __responseXml = new XElement("result",
                                new XElement("Code", __errCode),
                                new XElement("Msg", "No Record"),
                                new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
            } else {
                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("CompNo", p.wCompNo),
                                            new XElement("CageCodeIn", p.wCageCodeIn),
                                            new XElement("CurrentRollingCount", p.wCurrRollCnt),
                                            new XElement("CurrentRolling", p.wCurrRolling),
                                            new XElement("CurrentMarkerCount", p.wCurrIOUCnt),
                                            new XElement("CurrentMarker", p.wCurrIOU),
                                            new XElement("LastMonthCount", p.wPrevMthRollCnt),
                                            new XElement("CurrentMonthCount", p.wCurrMthRollCnt),
                                            new XElement("CurrentMassCount", p.wCurrMassCnt),
                                            new XElement("CurrentVIPRoomCount", p.wCurrVIPRoomCnt),
                                            new XElement("CurrentBPlayCount", p.wCurrBPlayCnt),
                                            new XElement("CurrentOperateCount", p.wCurrOperateCnt)
                                            ));
                }
            }
        }

        // 更新代理負責人
        private void UpdateAgentAssistance() {
            GetAgentByCodeInResult _rt = _webApiInfo.GetAgentByCodeIn(__agentCodeIn).FirstOrDefault();
            if (String.IsNullOrEmpty(__agentCodeIn)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else if (_rt == null || _rt.wAgentCodeIn == null) {
                __errCode = 2;
                __errMsg = "Agent not exist";
            } else {

                String _bdGroup = string.Empty;
                String _priResponseStaff = string.Empty;
                String _priResponseTel = string.Empty;
                String _secResponseStaff = string.Empty;
                String _secResponseTel = string.Empty;
                String _marketResponseStaff = string.Empty;
                String _marketResponseTel = string.Empty;
                String _overseaResponseStaff = string.Empty;
                String _overseaResponseTel = string.Empty;
                String _senseResponseStaff = string.Empty;
                String _senseResponseTel = string.Empty;
                String _mainResponseStaff = string.Empty;
                String _mainResponseTel = string.Empty;


                if (__valCollect["bdGroup"] is string) _bdGroup = __valCollect["bdGroup"].ToString();
                if (__valCollect["priResponseStaff"] is string) _priResponseStaff = __valCollect["priResponseStaff"].ToString();
                if (__valCollect["priResponseTel"] is string) _priResponseTel = __valCollect["priResponseTel"].ToString();
                if (__valCollect["secResponseStaff"] is string) _secResponseStaff = __valCollect["secResponseStaff"].ToString();
                if (__valCollect["secResponseTel"] is string) _secResponseTel = __valCollect["secResponseTel"].ToString();
                if (__valCollect["marketResponseStaff"] is string) _marketResponseStaff = __valCollect["marketResponseStaff"].ToString();
                if (__valCollect["marketResponseTel"] is string) _marketResponseTel = __valCollect["marketResponseTel"].ToString();
                if (__valCollect["overseaResponseStaff"] is string) _overseaResponseStaff = __valCollect["overseaResponseStaff"].ToString();
                if (__valCollect["overseaResponseTel"] is string) _overseaResponseTel = __valCollect["overseaResponseTel"].ToString();
                if (__valCollect["senseResponseStaff"] is string) _senseResponseStaff = __valCollect["senseResponseStaff"].ToString();
                if (__valCollect["senseResponseTel"] is string) _senseResponseTel = __valCollect["senseResponseTel"].ToString();
                if (__valCollect["mainResponseStaff"] is string) _mainResponseStaff = __valCollect["mainResponseStaff"].ToString();
                if (__valCollect["mainResponseTel"] is string) _mainResponseTel = __valCollect["mainResponseTel"].ToString();

                List<GetAgentAssistanceResult> _result = _webApiInfo.GetAgentAssistance(new GetCRMAgentCodeInRt() { pAgentCodeIn = __agentCodeIn }, ref __errMsg);
                if (_result != null && _result.Any()) {
                    GetAgentAssistanceResult _data = _result.FirstOrDefault();
                    _data.wBdGroup = _bdGroup;
                    _data.wPriResponseStaff = _priResponseStaff;
                    _data.wPriResponseTel = _priResponseTel;
                    _data.wSecResponseStaff = _secResponseStaff;
                    _data.wSecResponseTel = _secResponseTel;
                    _data.wMarketResponseStaff = _marketResponseStaff;
                    _data.wMarketResponseTel = _marketResponseTel;
                    _data.wOverseaResponseStaff = _overseaResponseStaff;
                    _data.wOverseaResponseTel = _overseaResponseTel;
                    _data.wSenseResponseStaff = _senseResponseStaff;
                    _data.wSenseResponseTel = _senseResponseTel;
                    _data.wMainResponseStaff = _mainResponseStaff;
                    _data.wMainResponseTel = _mainResponseTel;
                    _data.wUpdBy = 1000000000;
                    _data.wUpdDt = DateTime.UtcNow.AddHours(8);
                    try {
                        List<GetAgentAssistanceResult> _Lst = new List<GetAgentAssistanceResult>();
                        _Lst.Add(_data);
                        _webApiInfo.SetAgentAssistance(new SetAgentAssistanceRt() { pData = _Lst, bActionType = 'U' }, ref __errCode, ref __errMsg);  // [spa].[SetAgentAssistance]  need to do
                    } catch (Exception ex) {
                        __errCode = 2;
                        __errMsg = ex.Message;
                    }

                } else {
                    GetAgentAssistanceResult _data = new GetAgentAssistanceResult() {
                        wAgentCodeIn = __agentCodeIn,
                        wBdGroup = _bdGroup,
                        wPriResponseStaff = _priResponseStaff,
                        wPriResponseTel = _priResponseTel,
                        wSecResponseStaff = _secResponseStaff,
                        wSecResponseTel = _secResponseTel,
                        wMarketResponseStaff = _marketResponseStaff,
                        wMarketResponseTel = _marketResponseTel,
                        wOverseaResponseStaff = _overseaResponseStaff,
                        wOverseaResponseTel = _overseaResponseTel,
                        wSenseResponseStaff = _senseResponseStaff,
                        wSenseResponseTel = _senseResponseTel,
                        wMainResponseStaff = _mainResponseStaff,
                        wMainResponseTel = _mainResponseTel,
                        wUpdBy = 1000000000,
                        wUpdDt = DateTime.UtcNow.AddHours(8)
                    };

                    try {
                        List<GetAgentAssistanceResult> _Lst = new List<GetAgentAssistanceResult>();
                        _Lst.Add(_data);
                        _webApiInfo.SetAgentAssistance(new SetAgentAssistanceRt() { pData = _Lst, bActionType = 'I' }, ref __errCode, ref __errMsg);  // [spa].[SetAgentAssistance]  need to do
                    } catch (Exception ex) {
                        __errCode = 2;
                        __errMsg = ex.Message;
                    }
                }

            }

            if (__errCode == 0) {
                __responseXml = new XElement("result",
                                new XElement("Code", __errCode),
                                new XElement("Msg", "Success"),
                                new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
            } else {
                __responseXml = new XElement("result",
                                new XElement("Code", __errCode),
                                new XElement("Msg", __errMsg),
                                new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
            }
        }

        private void GetLatest3MonthsRollingLoc() {
            if (string.IsNullOrEmpty(__agentCodeIn) || string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<spqGetRolling3MthByLoctionGrpResult> _result = _webApiInfo.GetRolling3MthByLoctionGrp(
                    new GetRolling3MthByLoctionGrpRt() {
                        pAgentCodeIn = __agentCodeIn,
                        pYearMth = __yearMth
                    }, ref __errMsg);

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("location", p.wLocationCName),
                                            new XElement("currency", p.wCurrCode),
                                            new XElement("rollingThisMonth", Math.Round(p.wRollingThisMonth ?? 0, 0, MidpointRounding.AwayFromZero)),
                                            new XElement("rollingLastMonth", Math.Round(p.wRollingPrevious1Month ?? 0, 0, MidpointRounding.AwayFromZero)),
                                            new XElement("rollingPast2Month", Math.Round(p.wRollingPrevious2Month ?? 0, 0, MidpointRounding.AwayFromZero)),
                                            new XElement("cashRollingThisMonth", Math.Round(p.wRollingCashThisMonth ?? 0, 0, MidpointRounding.AwayFromZero)),
                                            new XElement("cashRollingLastMonth", Math.Round(p.wRollingCashPrevious1Month ?? 0, 0, MidpointRounding.AwayFromZero)),
                                            new XElement("cashRollingPast2Month", Math.Round(p.wRollingCashPrevious2Month ?? 0, 0, MidpointRounding.AwayFromZero)),
                                            new XElement("checkInCountThisMonth", p.wCheckInCntThisMonth),
                                            new XElement("checkInCountLastMonth", p.wCheckInCntPrevious1Month),
                                            new XElement("checkInCountPast2Month", p.wCheckInCntPrevious2Month),
                                            new XElement("lastCheckInDate", p.wLastCheckInDate)
                                            ));
                }
            }
        }
    }
}