using RollsMary.Data.Infos.WebApi;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Web.Helpers;
using System;
using System.Collections.Specialized;
using System.Linq;
using System.Web.UI.WebControls;
using System.Xml.Linq;

namespace RollsMary.Web.Api_For_UO.AgentInfo {
    public partial class AgentSummaryAppsElite : System.Web.UI.Page {
        NameValueCollection __valCollect;

        XElement __responseXml = new XElement("Empty");
        ApiUtil _util = new ApiUtil();
        WebApiInfo _webApiInfo = new WebApiInfo();
        //Data.Infos.Base.BaseInfo _baseInfo = new Data.Infos.Base.BaseInfo();

        string __systemId = string.Empty;
        string __licenseKey = string.Empty;
        string __apiName = string.Empty;
        string __agentCode = string.Empty;
        string __eliteCardNo = string.Empty;
        string __yearMth = string.Empty;
        int __compNo = 0;

        int? __errCode = 0;
        string __errMsg = string.Empty;

        Int64 __rowID = 0;
        DateTime __date;
        string __agentCodeIn = string.Empty;
        string __eliteCodeIn = string.Empty;
        string __Type = string.Empty;
        string __refNo = string.Empty;
        string __tranNo = string.Empty;
        string __year = string.Empty;
        string __month = string.Empty;
        string __bonusPtType = string.Empty;
        string __expType = string.Empty;
        string __orderKey = "";
        int __pageSize = 0;
        int __page = 0;
        string __searchKey = "";


        protected void Page_Load(object sender, EventArgs e) {
            if (!IsPostBack) {
                DateTime __startCallDate = DateTime.Now;
                WebApiLogUtil _logUtil = new WebApiLogUtil();
                try {
                    string _postData = string.Empty;
                    if (Request.Form.Count > 0) {
                        __valCollect = Request.Form;
                        foreach (string _key in Request.Form.AllKeys) {
                            _postData += string.Format("{0}={1}&", _key, Request.Form.GetValues(_key)[0]);
                        }
                    } else
                        __valCollect = SysUtil.Decrpt_And_Convert(Request.RawUrl, false);

                    if (__valCollect["system_Id"] is string) __systemId = __valCollect["system_Id"].ToString();
                    if (__valCollect["license_Key"] is string) __licenseKey = __valCollect["license_Key"].ToString();
                    if (__valCollect["apiName"] is string) __apiName = __valCollect["apiName"].ToString();
                    if (__valCollect["agentCode"] is string) __agentCode = __valCollect["agentCode"].ToString();
                    if (__valCollect["eliteCardNo"] is string) __eliteCardNo = __valCollect["eliteCardNo"].ToString();
                    if (__valCollect["yearMth"] is string) __yearMth = __valCollect["yearMth"].ToString();
                    if (__valCollect["compNo"] is string) int.TryParse(__valCollect["compNo"].ToString(), out __compNo);

                    if (__valCollect["rowID"] is string) Int64.TryParse(__valCollect["rowID"].ToString(), out __rowID);
                    if (__valCollect["date"] is string) {
                        DateTime.TryParse(__valCollect["date"].ToString(), out __date);
                        if (__date != null) __date = __date.AddDays(1);
                    }

                    if (__valCollect["agentCodeIn"] is string) __agentCodeIn = __valCollect["agentCodeIn"].ToString();
                    if (__valCollect["refNo"] is string) __refNo = __valCollect["refNo"].ToString();
                    if (__valCollect["selectType"] is string) __Type = __valCollect["selectType"].ToString();
                    if (__valCollect["tranNo"] is string) __tranNo = __valCollect["tranNo"].ToString();
                    if (__valCollect["year"] is string) __year = __valCollect["year"].ToString();
                    if (__valCollect["month"] is string) __month = __valCollect["month"].ToString();
                    if (__valCollect["searchKey"] is string) __searchKey = __valCollect["searchKey"].ToString();
                    if (__valCollect["orderKey"] is string) __orderKey = __valCollect["orderKey"].ToString();
                    if (__valCollect["pageSize"] is string) Int32.TryParse(__valCollect["pageSize"].ToString(), out __pageSize);
                    if (__valCollect["page"] is string) Int32.TryParse(__valCollect["page"].ToString(), out __page);

                    if (SysUtil.IsApiLicense_Ok(__systemId, __licenseKey)) {
                        _util.HttpContextCurrentAppSet("gbFromUO", "Y");

                        if (string.IsNullOrEmpty(__eliteCodeIn) && !string.IsNullOrEmpty(__eliteCardNo)) {
                            var _mElite = _webApiInfo.GetEliteCustInfo(new GetEliteCustInfoRt() { pCName = "", pCardNum = __eliteCardNo, pEName = "", pEliteCodeIn = "", pID = "", pPhone = "" }, ref __errMsg);

                            if (_mElite.Any()) {
                                if (_mElite.FirstOrDefault().wCardNum == __eliteCardNo) {
                                    __eliteCodeIn = _mElite.FirstOrDefault().wEliteCodeIn;
                                }
                            }
                        }

                        switch (__apiName) {
                            // 00_01_00_customer - juen wah club
                            case "eliteMemberSummary":
                                GetEliteMemberSymmary();
                                break;

                            // 00_02_01_agent - juen wah club - Rolling.jpg
                            case "rollingSummary":
                                GetRollingSummary();
                                break;

                            // 00_02_10_agent - juen wah club - Rolling - Account Detail
                            // 00_01_01_customer - juen wah club - Marker - Account Detail
                            case "rollingCompSummary":
                                GetRollingCompanySummary();
                                break;

                            // 00_02_11_agent - juen wah club - Rolling - Account Detail - VIP club_Marker detail
                            // 00_01_02_customer - juen wah club - Marker - Account Detail - VIP club_Marker detail
                            case "rollingList":
                                GetRollingList();
                                break;

                            // 00_02_02_agent - juen wah club - WinLose.jpg
                            case "winLossSummary":
                                GetWinLossSummary();
                                break;

                            // 00_02_09_agent - juen wah club - WinLose
                            case "winLossList":
                                GetWinLossList();
                                break;

                            // 00_02_03_agent - juen wah club - Total Expenses
                            case "expenseSummary":
                                GetExpenseSummary();
                                break;

                            // 00_02_04_agent - juen wah club - Share Credit - Account Detail
                            // 00_01_05_customer - juen wah club - Share Credit - Account Detail
                            case "expenseGrpSummary":
                                GetExpenseGroupSummary();
                                break;

                            // 00_02_06_agent - juen wah club - Share Credit - Account Detail - VIP Club total expenses
                            // 00_02_05_agent - juen wah club - Share Credit - Account Detail - Card total expenses.jpg
                            // 00_02_08_agent - juen wah club - Share Credit􀂀wynn􀂁- Account Detail - VIP Club total expenses
                            // 00_02_07_agent - juen wah club - Share Credit􀂀wynn􀂁- Account Detail - Card total expenses
                            // 00_01_06_customer - juen wah club - Share Credit - Account Detail - VIP Club total expenses
                            // 00_01_07_customer - juen wah club - Share Credit - Account Detail - Card total expenses
                            // 00_01_08_customer - juen wah club - Share Credit􀂀wynn􀂁- Account Detail - VIP Club total expenses
                            // 00_01_09_customer - juen wah club - Share Credit􀂀wynn􀂁- Account Detail - Card total expenses                        
                            case "expenseList":
                                GetExpenseList();
                                break;

                            // 00_01_10_customer - juen wah club - Share Credit - Account Detail - Special Credit
                            // 00_01_11_customer - juen wah club - Share Credit􀂀wynn􀂁- Account Detail - Special Credit
                            //case "creditList":
                            //    GetCreditList();
                            //    break;

                            // 00_01_12_customer - juen wah club - gift
                            case "giftList":
                                GetGiftList();
                                break;

                            case "iouCompSummary":
                                GetCustomerIOUPerCompany();
                                break;
                            case "iouCustList":
                                GetEliteCustomerIOUList();
                                break;
                            default:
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
                    //WriteApiLogRt pRt = new WriteApiLogRt() {
                    //    pCompNo = 99,
                    //    pApiName = __apiName,
                    //    pQueryStr = SysUtil.Decrpt_And_ConvertToString(Request.RawUrl, false),
                    //    pPostData = _postData,
                    //    pTranType = "I",
                    //    pSrc = "UOAppsEli",
                    //    pResponse = __responseXml.ToString(),
                    //    pReferRID = null,
                    //    pStatus = "O",
                    //    pActionDt = null,
                    //    pType = ""
                    //};

                    //_webApiInfo.WriteApiLog(pRt, ref __errCode, ref __errMsg);

                    //Log
                    _logUtil.LogApi("API_UOAppElite", "AgentSummaryAppsElite", __apiName, __startCallDate, __valCollect, __responseXml);
                    Response.Write(__responseXml.ToString());
                } catch (Exception ex) {
                    string _responseStr = "[Err]" + ex.Message + "\r\n" + ex.StackTrace + "\r\n";
                    Response.Write(string.Format("{0}\t{1}\r\n{2}\r\n\r\n", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME), "", _responseStr));
                    _logUtil.LogApi("API_UOAppElite", "AgentSummaryAppsElite", __apiName, __startCallDate, __valCollect, string.Empty, ex);
                }
            }
        }

        private void GetEliteCustomerIOUList() {
            //accountA3
            if ((__agentCodeIn == null || __compNo == 0)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetEliUoCustomerIOUList(new GetEliUoCustomerIOUListRt() { pEliteCodeIn = __agentCodeIn, pCompNo = __compNo, pDate = __date }, ref __errMsg).ToList();

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("agentCodeIn", p.wAgentCodeIn),
                                            new XElement("borrowerCName", p.wBorrowerCName),
                                            new XElement("borrowerIouAmount", p.wBorrowerIouAmt),
                                            new XElement("pendingAmount", Convert.ToDouble(p.wPendingAmount)),
                                            new XElement("refNo", p.wRefNo),
                                            new XElement("CreditDay", p.wCreditDay),
                                            new XElement("curDateTime", ((DateTime)p.wCurDateTime).ToString(ConstantString.STR_DATETIME)),
                                            new XElement("daysPassed", p.wDaypassed)
                                           ));
                }
            }
        }

        private void GetEliteMemberSymmary() {
            //account_A
            if ((string.IsNullOrEmpty(__eliteCodeIn))) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetEliUoEliteMemberSummary(new GetEliUoEliteMemberSummaryRt() { pEliteCodeIn = __eliteCodeIn }, ref __errMsg).ToList();

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),

                                    from p in _result
                                    select new XElement("Data",
                                    new XElement("eliteCodeIn", p.wEliteCodeIn),
                                    new XElement("iouCreditAmount", p.iouCreditAmount),
                                    new XElement("personalIou", p.personalIou),
                                    new XElement("creditGrantedShare", p.wCreditGrantedShare),
                                    new XElement("remainPointShare", p.wRemainPointShare),
                                    new XElement("creditGrantedNonShare", p.wCreditGrantedNonShare),
                                    new XElement("remainPointNonShare", p.wRemainPointNonShare)
                                      ));
                }
            }
        }

        private void GetRollingSummary() {
            //account_A
            if ((string.IsNullOrEmpty(__eliteCodeIn) || string.IsNullOrEmpty(__agentCodeIn)) && string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetEliUoEliteRollingSummary(new GetEliUoEliteRollingSummaryRt() { pAgentCodeIn = __agentCodeIn, pEliteCodeIn = __eliteCodeIn, pYearMth = __yearMth }, ref __errMsg).ToList();

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),

                                    from p in _result
                                    select new XElement("Data",
                                    new XElement("eliteCodeIn", p.eliteCodeIn),
                                    new XElement("custCName", p.custCName),
                                    new XElement("amount", p.amount)
                                      ));
                }
            }
        }
        private void GetRollingCompanySummary() {
            //account_A
            if ((string.IsNullOrEmpty(__eliteCodeIn) || string.IsNullOrEmpty(__agentCodeIn)) && string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetEliUoEliteRollingCompanySummary(new GetEliUoEliteRollingCompanySummaryRt() { pAgentCodeIn = __agentCodeIn, pEliteCodeIn = __eliteCodeIn, pYearMth = __yearMth }, ref __errMsg).ToList();

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),

                                    from p in _result
                                    select new XElement("Data",
                                    new XElement("compNo", p.compNo),
                                    new XElement("compCName", p.compCName),
                                    new XElement("amount", p.amount)
                                      ));
                }
            }
        }

        private void GetRollingList() {
            //account_A
            if ((string.IsNullOrEmpty(__eliteCodeIn) || string.IsNullOrEmpty(__agentCodeIn)) && (string.IsNullOrEmpty(__yearMth) && __compNo == 0)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetEliUoEliteRollingList(new GetEliUoEliteRollingListRt() { pAgentCodeIn = __agentCodeIn, pEliteCodeIn = __eliteCodeIn, pYearMth = __yearMth, pCompNo = __compNo.ToString() }, ref __errMsg);

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),

                                    from p in _result
                                    select new XElement("Data",
                                    new XElement("inDateTime", p.inDateTime.HasValue ? p.inDateTime.Value.ToString(ConstantString.STR_DATETIME) : DateTime.MinValue.ToString(ConstantString.STR_DATETIME)),
                                    new XElement("custCName", p.outDateTime.HasValue ? p.outDateTime.Value.ToString(ConstantString.STR_DATETIME) : DateTime.MinValue.ToString(ConstantString.STR_DATETIME)),
                                    new XElement("cardCode", p.cardCode),
                                    new XElement("compNo", p.compNo),
                                    new XElement("compCName", p.compCName),
                                    new XElement("agentCodeIn", p.agentCodeIn),
                                    new XElement("eliteCodeIn", p.eliteCodeIn),
                                    new XElement("rolling", p.rolling),
                                    new XElement("winLossAmount", p.winLossAmount),
                                    new XElement("tranNo", p.tranNo),
                                    new XElement("yearMth", p.yearMth)
                                      ));
                }
            }
        }

        private void GetWinLossSummary() {
            //account_A
            if ((string.IsNullOrEmpty(__eliteCodeIn) || string.IsNullOrEmpty(__agentCodeIn)) && string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) must be provided";
            } else {
                var _result = _webApiInfo.GetEliUoEliteWinLossSummary(new GetEliUoEliteWinLossSummaryRt() { pAgentCodeIn = __agentCodeIn, pEliteCodeIn = __eliteCodeIn, pYearMth = __yearMth }, ref __errMsg).ToList();

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),

                                    from p in _result
                                    select new XElement("Data",
                                    new XElement("eliteCodeIn", p.eliteCodeIn),
                                    new XElement("custCName", p.custCName),
                                    new XElement("amount", p.amount)
                                      ));
                }
            }
        }

        private void GetWinLossList() {
            if ((string.IsNullOrEmpty(__eliteCodeIn) || string.IsNullOrEmpty(__agentCodeIn)) && string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) must be provided";
            } else {
                var _result = _webApiInfo.GetEliUoEliteWinLossList(new GetEliUoEliteWinLossListRt() { pAgentCodeIn = __agentCodeIn, pEliteCodeIn = __eliteCodeIn, pYearMth = __yearMth }, ref __errMsg).ToList();

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),

                                    from p in _result
                                    select new XElement("Data",
                                    new XElement("custName", p.custCName),
                                    new XElement("compCName", p.compCName),
                                    new XElement("inDateTime", p.inDateTime.HasValue ? p.inDateTime.Value.ToString(ConstantString.STR_DATETIME) : DateTime.MinValue.ToString(ConstantString.STR_DATETIME)),
                                    new XElement("endDateTime", p.endDateTime.HasValue ? p.endDateTime.Value.ToString(ConstantString.STR_DATETIME) : DateTime.MinValue.ToString(ConstantString.STR_DATETIME)),
                                    new XElement("amount", p.amount)
                                      ));
                }
            }
        }

        private void GetExpenseSummary() {
            //account_A
            if ((string.IsNullOrEmpty(__eliteCodeIn) || string.IsNullOrEmpty(__agentCodeIn)) && string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetEliUoEliteExpenseSummary(new GetEliUoEliteExpenseSummaryRt() { pEliteCodeIn = __eliteCodeIn, pAgentCodeIn = __agentCodeIn, pYearMth = __yearMth }, ref __errMsg).ToList();

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),

                                    from p in _result
                                    select new XElement("Data",
                                    new XElement("eliteCodeIn", p.wEliteCodEIn),
                                    new XElement("custCName", p.wCustCName),
                                    new XElement("shareAmount", p.wMonthlyExp_Share),
                                    new XElement("nonshareAmount", p.wMonthlyExp_NonShare)
                                      ));
                }
            }
        }

        private void GetExpenseGroupSummary() {
            //account_A
            if ((string.IsNullOrEmpty(__eliteCodeIn) || string.IsNullOrEmpty(__agentCodeIn)) && string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetEliUoEliteExpenseGroupSummary(new GetEliUoEliteExpenseGroupSummaryRt() { pEliteCodeIn = __eliteCodeIn, pAgentCodeIn = __agentCodeIn, pYearMth = __yearMth }, ref __errMsg).ToList();

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),

                                    from p in _result
                                    select new XElement("Data",
                                    new XElement("eliteCodeIn", p.wEliteCodeIn),
                                    new XElement("custCName", p.custCName),
                                    new XElement("creditGrantedShare", p.creditGrantedShare),
                                    new XElement("remainPointShare", p.remainPointShare),
                                    new XElement("shareExpense", p.shareExpense),
                                    new XElement("shareCardExpense", p.shareCardExpense),
                                    new XElement("creditGrantedNonShare", p.creditGrantedNonShare),
                                    new XElement("remainPointNonShare", p.remainPointNonShare),
                                    new XElement("nonshareExpense", p.nonshareExpense)
                                      ));
                }
            }
        }

        private void GetExpenseList() {
            //account_A
            if ((string.IsNullOrEmpty(__eliteCodeIn) || string.IsNullOrEmpty(__agentCodeIn)) && string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetEliUoEliteExpenseList(new GetEliUoEliteExpenseListRt() { pAgentCodeIn = __agentCodeIn, pEliteCodeIn = __eliteCodeIn, pYearMth = __yearMth, pBonusPtType = __bonusPtType, pExpType = __expType }, ref __errMsg).ToList();

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),

                                    from p in _result
                                    select new XElement("Data",
                                    new XElement("voucherDateTime", p.wVoucherDt),
                                    new XElement("coucherNo", p.wVoucherNo),
                                    new XElement("shopName", p.wShopName),
                                    new XElement("compCName", p.wCName),
                                    new XElement("custName", p.wCustName),
                                    new XElement("consumedPoint", p.consumedPoint)
                                      ));
                }
            }
        }

        private void GetCreditList() {
            //account_A
            if ((string.IsNullOrEmpty(__eliteCodeIn))) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetEliUoEliteSummary_Amount(new GetEliUoEliteSummary_AmountRt() { pEliteCodeIn = __eliteCodeIn }, ref __errMsg).ToList();

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),

                                    from p in _result
                                    select new XElement("Data",
                                    new XElement("eliteCodeIn", p.wEliteCodeIn),
                                    new XElement("personalIou", p.wIOUAmount),
                                    new XElement("creditShareAmount", p.wCreditShareAmount),
                                    new XElement("creditNonShareAmount", p.wCreditNonShareAmount)
                                      ));
                }
            }
        }

        private void GetGiftList() {
            //account_A
            if ((string.IsNullOrEmpty(__eliteCodeIn))) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetEliUoEliteGiftList(new GetEliUoEliteGiftListRt() { pEliteCodeIn = __eliteCodeIn }, ref __errMsg).ToList();

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),

                                    from p in _result
                                    select new XElement("Data",
                                    new XElement("eliteCodeIn", p.wEliteCodeIn),
                                    new XElement("custCName", p.wCustCName),
                                    new XElement("effectiveDate", p.wDtExp),
                                    new XElement("giftCode", p.wTypeCd),
                                    new XElement("giftName", p.wTypeDesc)
                                      ));
                }
            }
        }

        private void GetCustomerIOUPerCompany() {
            //account_A
            if ((string.IsNullOrEmpty(__eliteCodeIn)) && (__date.GetHashCode() == 0) || __date == null) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetEliUoEliteCustomerIOUPerCompany(new GetEliUoEliteCustomerIOUPerCompanyRt() { pEliteCodeIn = __eliteCodeIn, pData = __date }, ref __errMsg).ToList();

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),

                                    from p in _result
                                    select new XElement("Data",
                                    new XElement("compNo", p.compNo),
                                    new XElement("compCName", p.compCName),
                                    new XElement("iouAmount", p.iouAmount)
                                      ));
                }
            }
        }
    }
}