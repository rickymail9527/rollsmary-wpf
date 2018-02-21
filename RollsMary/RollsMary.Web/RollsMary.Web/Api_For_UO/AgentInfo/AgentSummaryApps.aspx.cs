using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Data.Infos.WebApi;
//using RollsMary.Data.RequestModels.Settlement;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
using RollsMary.Web.Helpers;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using System.Web.UI.WebControls;
using System.Xml.Linq;

namespace RollsMary.Web.Api_For_UO.AgentInfo {
    public partial class AgentSummaryApps : System.Web.UI.Page {

        NameValueCollection __valCollect;

        XElement __responseXml = new XElement("Empty");
        ApiUtil _util = new ApiUtil();
        WebApiInfo _webApiInfo = new WebApiInfo();
        //Data.Infos.Base.BaseInfo _baseInfo = new Data.Infos.Base.BaseInfo();
        //Data.Infos.Settlement.SettlementInfo _settleInfo = new Data.Infos.Settlement.SettlementInfo();

        string __systemId = string.Empty;
        string __licenseKey = string.Empty;
        string __apiName = string.Empty;
        string __agentCode = string.Empty;
        string __cardNo = string.Empty;
        string __yearMth = string.Empty;
        int __compNo = 0;
        string __cageCodeIn = string.Empty;
        string __vipRoomId = string.Empty;

        int? __errCode = 0;
        string __errMsg = string.Empty;

        Int64 __rowID = 0;
        DateTime __date;
        string __agentCodeIn = string.Empty;
        string __dnAgentCodeIn = string.Empty;
        string __Type = string.Empty;
        string __refNo = string.Empty;
        string __tranNo = string.Empty;
        string __year = string.Empty;
        string __month = string.Empty;
        string __spIOUType = string.Empty;
        string __iouType = "N";
        string __isPenaltyOrOverdue = "N";
        string __orderKey = "";
        int __pageSize = 0;
        int __page = 0;
        Int16 __bonusPtType = 0;
        string __searchKey = "";
        int __noMonth = 3;
        string __currCode = string.Empty;
        string __locationGrp = string.Empty;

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
                    if (__valCollect["cardNo"] is string) __cardNo = __valCollect["cardNo"].ToString();
                    if (__valCollect["yearMth"] is string) __yearMth = __valCollect["yearMth"].ToString();
                    if (__valCollect["compNo"] is string) int.TryParse(__valCollect["compNo"].ToString(), out __compNo);
                    if (__valCollect["roomId"] is string) __vipRoomId = __valCollect["roomId"].ToString();

                    if (__valCollect["rowID"] is string) Int64.TryParse(__valCollect["rowID"].ToString(), out __rowID);
                    if (__valCollect["date"] is string) {
                        DateTime.TryParse(__valCollect["date"].ToString(), out __date);
                        if (__date != null) __date = __date.AddDays(1);
                    }

                    if (__valCollect["agentCodeIn"] is string) __agentCodeIn = __valCollect["agentCodeIn"].ToString();
                    if (__valCollect["dnAgentCodeIn"] is string) __dnAgentCodeIn = __valCollect["dnAgentCodeIn"].ToString();
                    if (__valCollect["refNo"] is string) __refNo = __valCollect["refNo"].ToString();
                    if (__valCollect["selectType"] is string) __Type = __valCollect["selectType"].ToString();
                    if (__valCollect["tranNo"] is string) __tranNo = __valCollect["tranNo"].ToString();
                    if (__valCollect["year"] is string) __year = __valCollect["year"].ToString();
                    if (__valCollect["month"] is string) __month = __valCollect["month"].ToString();
                    if (__valCollect["bonusPtType"] is string) Int16.TryParse(__valCollect["bonusPtType"].ToString(), out __bonusPtType);
                    if (__valCollect["iouType"] is string) __iouType = __valCollect["iouType"].ToString();
                    if (__valCollect["isPenaltyOrOverdue"] is string) __isPenaltyOrOverdue = __valCollect["isPenaltyOrOverdue"].ToString();
                    if (__valCollect["searchKey"] is string) __searchKey = __valCollect["searchKey"].ToString();
                    if (__valCollect["orderKey"] is string) __orderKey = __valCollect["orderKey"].ToString();
                    if (__valCollect["pageSize"] is string) Int32.TryParse(__valCollect["pageSize"].ToString(), out __pageSize);
                    if (__valCollect["page"] is string) Int32.TryParse(__valCollect["page"].ToString(), out __page);
                    if (__valCollect["noMonth"] is string) Int32.TryParse(__valCollect["noMonth"].ToString(), out __noMonth);

                    if (__valCollect["currCode"] is string) __currCode = __valCollect["currCode"].ToString();
                    if (__valCollect["locationGrp"] is string) __locationGrp = __valCollect["locationGrp"].ToString();

                    __currCode = string.IsNullOrEmpty(__currCode) ? string.Empty : __currCode;
                    __locationGrp = string.IsNullOrEmpty(__locationGrp) ? string.Empty : __locationGrp;

                    if (SysUtil.IsApiLicense_Ok(__systemId, __licenseKey)) {
                        _util.HttpContextCurrentAppSet("gbFromUO", "Y");

                        if (string.IsNullOrEmpty(__agentCode) && !string.IsNullOrEmpty(__cardNo)) {
                            var _mAgent = _webApiInfo.GetAgentBySmartCard(new GetAgentBySmartCardRt() { pCardNo = __cardNo }, ref __errMsg);
                            if (_mAgent.Any()) {
                                __agentCode = _mAgent.FirstOrDefault().wAgentCode;
                            }
                        }

                        switch (__apiName) {
                            case "agentSummary": //account_A 總計
                                GetAgentSummary();
                                break;
                            //case "iouByCageList"://account_A2 
                            //    GetIouByCageList();
                            //    break;
                            case "iouSummary": //account_A1 
                                GetIouSummary();
                                break;
                            case "companyIouSummary": //account_A2
                                GetCompanyIouSummary();
                                break;
                            case "agentPenaltyLst": //account_A2.2
                                GetAgentPenaltyLst();
                                break;
                            case "iouRecordHis": //account_A2.3
                                GetIOURecordHis();
                                break;
                            case "agentIouList"://account_A3
                                GetAgentIOUList();
                                break;
                            case "borrowerIouRecord":   //account_A4.2
                                GetBorrowerIOURecord();
                                break;

                            case "agentSpIouList_Y":    //營運_1
                                GetAgentSpIOUList_Y();
                                break;
                            case "borrowerSpIouRecord_Y":   //營運_2
                                GetBorrowerSpIOURecord_Y();
                                break;

                            case "agentSpIouList_F":    //03_oversea_1
                                GetAgentSpIOUList_F();
                                break;
                            case "borrowerSpIouRecord_F":   //03_oversea_2
                                GetBorrowerSpIOURecord_F();
                                break;

                            case "iAmount": //account_A5
                                GetIAmount();
                                break;
                            case "iAmountDetail": //account_a6
                                GetIAmountDetail();
                                break;
                            case "bAmount": //account_A7
                                GetBAmount();
                                break;
                            case "bDepositorRecord": //account_A8
                                GetBDepositorRecord();
                                break;
                            case "monthInterestDeposit": //account_A9
                                GetMCapitalTran();
                                break;
                            case "monthInterestDepositDetail": //account_A10
                                GetMCapitalTranDtl();
                                break;
                            case "iouAmount":
                                GetIOUAmount();
                                break;
                            case "rolling":
                                GetRolling();
                                break;
                            case "agentCompanyRolling": //account_A11_part1
                                GetAgentCompanyRolling();
                                break;
                            case "agentCompanyRollWinLoss": //account_A11_part2 or account_A12
                                GetAgentCompanyRollWinLoss();
                                break;
                            case "agentCompanyRollWinLossDetail": //account_A13
                                GetAgentCompanyRollWinLossDetail();
                                break;
                            case "bonusPointSummary": //account_A15 upper part
                                GetBonusPointSummary();
                                break;
                            case "bonusPointTran": //account_A15 lower part
                                GetBonusPointTran();
                                break;
                            case "collectedBonusPoint": //account_A16
                                GetCollectedBonusPoint();
                                break;
                            case "currentMthBonusPoint": // account_A17
                                GetCurrMthBonusPoint();
                                break;
                            case "companyExpense": //account_A18
                                GetCompanyExpense();
                                break;
                            case "cardExpense": //account_A19
                                GetCardExpense();
                                break;
                            case "agentCommByComp": //account_A20
                                GetAgentCommByComp();
                                break;
                            case "companyCommByAgent": //account_A21
                                GetCompCommByAgent();
                                break;
                            case "expAmount":
                                GetExpAmount();
                                break;
                            case "bfDrinkAmount":
                                GetBFDrinkAmount();
                                break;
                            case "commDrinkAmount":
                                GetCommDrinkAmount();
                                break;
                            case "cardRight":
                                GetCardRight();
                                break;
                            case "agentCardList":
                                GetAgentCardList();
                                break;
                            case "cageTable":
                                GetVwTable();
                                break;
                            case "vipAgentSummary":     //account B
                                GetUoCurIOURollList();
                                break;
                            case "subAgentIncome":      //account_C
                                GetUoSubAgentIncome();
                                break;
                            case "subAgentInfo":        //account_C1.1
                                GetUoSubAgentInfo();
                                break;
                            case "subAgentInfoDtl":     //account_C2 Part A
                                GetUoSubAgentInfoDtl();
                                break;
                            case "agentIDCopy":         //account_C2 Part B
                                GetUoAgentIDCopy();
                                break;
                            case "agentTree":
                                GetUoAgentTree();
                                break;
                            case "dnAgentRolling":
                                getUoRollingByAgent();
                                break;
                            case "agentCardBal":
                                getUoAgentCardBal();
                                break;
                            case "agentCodeIn":
                                getUoAgentCodeIn();
                                break;
                            case "customerWinLoss":
                                getUoCustWinLoss();
                                break;
                            case "compList":
                                getUoCompLst();
                                break;
                            case "agentTranferTo":
                                getUoAgentTranferTo();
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
                    //    pSrc = "UOApps",
                    //    pResponse = __responseXml.ToString(),
                    //    pReferRID = null,
                    //    pStatus = "O",
                    //    pActionDt = null,
                    //    pType = ""
                    //};

                    //_webApiInfo.WriteApiLog(pRt, ref __errCode, ref __errMsg);

                    //Log
                    _logUtil.LogApi("API_UOApp", "AgentSummaryApps", __apiName, __startCallDate, __valCollect, __responseXml);
                    Response.Write(__responseXml.ToString());
                } catch (Exception ex) {
                    string _responseStr = "[Err]" + ex.Message + "\r\n" + ex.StackTrace + "\r\n";
                    Response.Write(string.Format("{0}\t{1}\r\n{2}\r\n\r\n", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME), "", _responseStr));
                    _logUtil.LogApi("API_UOApp", "AgentSummaryApps", __apiName, __startCallDate, __valCollect, string.Empty, ex);
                }
            }
        }

        private void GetAgentSummary() {
            //account_A
            if ((string.IsNullOrEmpty(__agentCodeIn))) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GeUoAgentSummary_Amount(new GetUoXRt() { pAgentCodeIn = __agentCodeIn, pCurrCode = __currCode, pLocationGrp = __locationGrp, pLocation = "macau" }, ref __errMsg);

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),

                                    from p in _result
                                    select new XElement("Data",
                                    new XElement("agentCodeIn", p.wAgentCodeIn),
                                    new XElement("totalIou", p.wTotalIouAmount),
                                    new XElement("personalIou", p.wIOUAmount),
                                    new XElement("subIou", p.wSubIOUAmount),
                                    new XElement("personalPen", p.wIOUPenalty),
                                    new XElement("subPen", p.wSubIOUPenalty),
                                    new XElement("personalIOUY", p.wSpIOUAmount_Y),
                                    new XElement("subIouY", p.wSpSubIOUAmountY),
                                    new XElement("personalIOUF", p.wSpIOUAmount_F),
                                    new XElement("subIouF", p.wSpSubIOUAmountF),
                                    new XElement("iAmount", p.wIAmount),
                                    new XElement("bAmount", p.wBAmount),
                                    new XElement("timeDepositAmount", p.wMthInterestAmount),
                                    new XElement("hasTimeDepositDtl", "Y"),
                                    new XElement("rollingAmount", p.wRollingAmount),
                                    new XElement("rollingAmountLine", p.wRollingAmountLine),
                                    new XElement("dnRollingAmount", p.wRollingAmountLine - Convert.ToDecimal(p.wRollingAmount)),
                                    //new XElement("expAmount", p.wExpAmount),
                                    //new XElement("bFDrinkAmount", p.wBFDrinkAmount),
                                    new XElement("drinkShareAmount", p.wDrinkShareAmount),
                                    new XElement("drinkNonShareAmount", p.wDrinkNonShareAmount),
                                    //new XElement("bFExpAmount", p.wBFExpAmount),
                                    new XElement("commAmount", p.wCommAmount)
                                      ));
                }
            }
        }

        //private void GetIouByCageList() {
        //    //account_A2
        //    if (__compNo == 0 || __agentCodeIn == "" || __Type == "") {
        //        __errCode = 2;
        //        __errMsg = "Invalid parameter(s) provided";
        //    }
        //    else {
        //        //List<spqGetUoIOUByCageResult> _result = _webApiInfo.GetUoIouByCageList(__agentCodeIn, __compNo, __Type, __date).ToList();
        //        List<spqGetUoIOUSummaryResult> _result = _webApiInfo.GetUoIouByCageList(__agentCodeIn, __compNo, __Type, __date).ToList();

        //        if (__errCode == 0) {
        //            __responseXml = new XElement("result",
        //                            new XElement("Code", __errCode),
        //                            new XElement("Msg", "Success"),
        //                            new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
        //                            new XElement("Count", _result.Count),
        //                            from p in _result
        //                            select new XElement("Data",
        //                            new XElement("compNo", p.wCompNo),
        //                            new XElement("compCName", p.wCompCName),
        //                            new XElement("agentCode", p.wAgentCode),
        //                            new XElement("agentCodeIn", p.wAgentCodeIn),
        //                            new XElement("agentName", p.wAgentCName),
        //                            new XElement("iouAmount", p.wAmount)
        //                                    ));
        //        }
        //    }
        //}

        private void GetIouSummary() {
            //account_A1
            if (__agentCodeIn == "" || __Type == "" || string.IsNullOrEmpty(__iouType)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                //List<spqGetUoIOUByCageResult> _result = _webApiInfo.GetUoIouByCageList(__agentCodeIn, __compNo, __Type, __date).ToList();
                var _result = new List<spqGetUoIOUSummaryResult>();
                List<spqGetUoSpecialIOUSummaryResult> _resultSp;
                if (__iouType == "N") {
                    _result = _webApiInfo.GetUoIouSummary(new GetUoIouSummaryRt() { pAgentCodeIn = __agentCodeIn, pType = __Type, pCompNo = __compNo, pDate = __date, pCurrCode = __currCode, pLocationGrp = __locationGrp }, ref __errMsg).ToList();
                } else {
                    _resultSp = _webApiInfo.GetUoSpIouSummary(new GetUoSpIouSummaryRt() { pAgentCodeIn = __agentCodeIn, pType = __Type, pCompNo = __compNo, pDate = __date, pIOUType = __iouType, pCurrCode = __currCode, pLocationGrp = __locationGrp }, ref __errMsg).ToList();
                    foreach (spqGetUoSpecialIOUSummaryResult _rec in _resultSp) {
                        spqGetUoIOUSummaryResult _tmpRec = new spqGetUoIOUSummaryResult();
                        SysUtil.CopyClassProperties(_rec, _tmpRec);
                        _result.Add(_tmpRec);
                    }
                }

                if (__isPenaltyOrOverdue == "Y") {
                    _result = _result.Where(q => q.wIsOverDue > 0 || q.wPenaltyAmt > 0).ToList();
                }

                if (_result.Count > 0) {
                    _result.Insert(0, new spqGetUoIOUSummaryResult() {
                        wAgentCName = Lang.txtTotal,
                        wAgentCode = "Total",
                        wAgentCodeIn = "-1",
                        wAmount = _result.Sum(q => q.wAmount),
                        wIsOverDue = _result.Where(q => q.wIsOverDue > 0).Count(),
                        wPenaltyAmt = _result.Sum(q => q.wPenaltyAmt)
                    });
                }

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                    new XElement("agentCode", p.wAgentCode),
                                    new XElement("agentName", p.wAgentCName),
                                    new XElement("agentCodeIn", p.wAgentCodeIn),
                                    new XElement("iouAmount", p.wAmount),
                                    new XElement("penaltyAmount", p.wPenaltyAmt),
                                    new XElement("isOverdue", p.wIsOverDue > 0 ? "Y" : "N")
                                    ));
                }
            }
        }

        private void GetCompanyIouSummary() {
            //account_A2
            if (__agentCodeIn == "" || __Type == "") {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GeUoCompanyIouSummary(new GeUoCompanyIouSummaryRt() { pDate = __date, pAgentCodeIn = __agentCodeIn, pType = __Type, pCurrCode = __currCode, pLocationGrp = __locationGrp }, ref __errMsg).ToList();

                if (_result.Count > 0) {
                    _result.Insert(0, new spqGetUoCompanyIouSummaryResult() {
                        compNo = -1,
                        compCName = Lang.txtTotal,
                        iouAmt = _result.Sum(q => q.iouAmt)
                    });
                }

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("selectType", __Type),
                                    new XElement("Count", _result.Count),

                                    from p in _result
                                    select new XElement("Data",
                                    new XElement("compNo", p.compNo),
                                    new XElement("compCName", p.compCName),
                                    new XElement("iouAmount", p.iouAmt)
                                   ));
                }
            }
        }

        private void GetAgentPenaltyLst() {
            //account_A2.2
            if (__agentCodeIn == "") {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetUoAgentPenaltyLst(new GetUoAgentPenaltyLstRt() { pAgentCodeIn = __agentCodeIn, pDateTime = __date, pCurrCode = __currCode, pLocationGrp = __locationGrp }, ref __errMsg);

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("selectType", __Type),
                                    new XElement("Count", _result.Count),

                                    from p in _result
                                    select new XElement("Data",
                                    new XElement("curDateTime", p.wCurDateTime.ToString(ConstantString.STR_DATETIME)),
                                    new XElement("refNo", p.wRefNo),
                                    new XElement("iouAmount", p.wAmount),
                                    new XElement("compCName", p.wCompCName),
                                    new XElement("penalty", p.wPenaltyAmt)
                                   ));
                }
            }
        }

        private void GetIOURecordHis() {
            //account_A2.3
            if (__refNo == "") {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetUoIOURecordHis(new GetUoIOURecordHisRt() { pRefNo = __refNo }, ref __errMsg);

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("selectType", __Type),
                                    new XElement("Count", _result.Count),

                                    from p in _result
                                    select new XElement("Data",
                                    new XElement("curDateTime", p.wCurDateTime.Value.ToString(ConstantString.STR_DATETIME)),
                                    new XElement("penalty", p.wPenaltyAmt),
                                    new XElement("amount", p.wAmount)
                                   ));
                }
            }
        }

        private void GetAgentIOUList() {
            //accountA3
            if ((__agentCodeIn == null || __compNo == 0)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<spqGetUoIOUByCageByAgentResult> _result = _webApiInfo.GetUoAgentIouList(new GetUoAgentIouListRt() { pAgentCodeIn = __agentCodeIn, pCompNo = __compNo, pDate = __date, pCurrCode = __currCode, pLocationGrp = __locationGrp }, ref __errMsg).ToList();

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("rowID", p.RowID),
                                            new XElement("agentCodeIn", p.wAgentCodeIn),
                                            new XElement("borrowerCName", p.wBorrower),
                                            new XElement("borrowerIouAmount", p.wAmount),
                                            new XElement("pendingAmount", (Convert.ToDouble(p.wAmount) - Convert.ToDouble(p.wTotSetAmt))),
                                            new XElement("refNo", p.wRefNo),
                                            new XElement("curDateTime", ((DateTime)p.wCurDateTime).ToString(ConstantString.STR_DATETIME)),
                                            new XElement("creditDay", p.wCreditDay),
                                            new XElement("daysPassed", DateTime.UtcNow.AddHours(8).Date.Subtract(p.wCurDateTime.Date).Days + 1)
                                           ));
                }
            }
        }

        private void GetBorrowerIOURecord() {
            //account_A4.2
            if ((__agentCodeIn == null || __compNo == 0 || __refNo == null)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<spqGetUoBorrowerIouRecordResult> _result = _webApiInfo.GetUoBorrowerIouRecord(new GetUoXRt() { pAgentCodeIn = __agentCodeIn, pRefNo = __refNo, pCompNo = __compNo, pCurrCode = __currCode, pLocationGrp = __locationGrp }, ref __errMsg).ToList();

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("borrowerCName", p.wBorrower),
                                            new XElement("borrowerIOUAmount", p.wAmount),
                                            new XElement("pendingAmount", p.wOutStandingAmount),
                                            new XElement("penaltyAmount", p.wPenaltyAmt),
                                            new XElement("compCName", p.wCompName),
                                            new XElement("orgDateTime", ((DateTime)p.wOrgDate).ToString(ConstantString.STR_DATETIME)),
                                            new XElement("refNo", p.wRefNo),
                                            new XElement("creditDay", p.wCreditDay),
                                            new XElement("daysPassed", p.wDaysPassed),
                                            new XElement("tranType", p.wTranType.Substring(0, p.wTranType.Length - 1)),
                                            new XElement("updByCName", p.wUpDByCName),
                                            new XElement("remark", p.wRemark)
                                            ));
                }
            }
        }

        private void GetAgentSpIOUList_Y() {
            // 營運_1
            __spIOUType = "Y";
            if ((__agentCodeIn == null || __spIOUType == null)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<spqGetUoSpecialIOUByCageByAgentResult> _result = _webApiInfo.GetUoAgentSpIouList(new GetUoXRt() { pAgentCodeIn = __agentCodeIn, pCompNo = __compNo, pDate = __date, pType = __spIOUType, pCurrCode = __currCode, pLocationGrp = __locationGrp }, ref __errMsg).ToList();

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("rowID", p.RowID),
                                            new XElement("agentCodeIn", p.wAgentCodeIn),
                                            new XElement("borrowerCName", p.wBorrower),
                                            new XElement("borrowerIouAmount", p.wAmount),
                                            new XElement("pendingAmount", (Convert.ToDouble(p.wAmount) - Convert.ToDouble(p.wTotSetAmt))),
                                            new XElement("betLocation", p.wBetLocation),
                                            new XElement("refNo", p.wRefNo),
                                            new XElement("curDateTime", ((DateTime)p.wCurDateTime).ToString(ConstantString.STR_DATETIME)),
                                            new XElement("creditDay", p.wCreditDay)

                                           ));
                }
            }
        }

        private void GetBorrowerSpIOURecord_Y() {
            // 營運_2
            __spIOUType = "Y";
            if ((__agentCodeIn == null || __refNo == null || __spIOUType == null)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<spqGetUoBorrowerSpecialIouRecordResult> _result = _webApiInfo.GetUoBorrowerSpIouRecord(new GetUoXRt() { pAgentCodeIn = __agentCodeIn, pRefNo = __refNo, pCompNo = __compNo, pType = __spIOUType, pCurrCode = __currCode, pLocationGrp = __locationGrp }, ref __errMsg).ToList();

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("borrowerCName", p.wBorrower),
                                            new XElement("borrowerIOUAmount", p.wAmount),
                                            new XElement("pendingAmount", p.wOutStandingAmount),
                                            new XElement("penaltyAmount", p.wPenaltyAmt),
                                            new XElement("compCName", p.wCompName),
                                            new XElement("orgDateTime", ((DateTime)p.wOrgDate).ToString(ConstantString.STR_DATETIME)),
                                            new XElement("betLocation", p.wBetLocation),
                                            new XElement("refNo", p.wRefNo),
                                            new XElement("creditDay", p.wCreditDay),
                                            new XElement("daysPassed", p.wDaysPassed),
                                            new XElement("tranType", p.wTranType.Substring(0, p.wTranType.Length - 1)),
                                            new XElement("updByCName", p.wUpDByCName),
                                            new XElement("remark", p.wRemark)
                                            ));
                }
            }
        }

        private void GetAgentSpIOUList_F() {
            // 03_oversea_1
            __spIOUType = "F";
            if ((__agentCodeIn == null || __spIOUType == null)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<spqGetUoSpecialIOUByCageByAgentResult> _result = _webApiInfo.GetUoAgentSpIouList(new GetUoXRt() { pAgentCodeIn = __agentCodeIn, pCompNo = __compNo, pDate = __date, pType = __spIOUType, pCurrCode = __currCode, pLocationGrp = __locationGrp }, ref __errMsg).ToList();

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("rowID", p.RowID),
                                            new XElement("agentCodeIn", p.wAgentCodeIn),
                                            new XElement("borrowerCName", p.wBorrower),
                                            new XElement("borrowerIouAmount", p.wAmount),
                                            new XElement("pendingAmount", (Convert.ToDouble(p.wAmount) - Convert.ToDouble(p.wTotSetAmt))),
                                            new XElement("siteName", p.wSiteName),
                                            new XElement("refNo", p.wRefNo),
                                            new XElement("curDateTime", ((DateTime)p.wCurDateTime).ToString(ConstantString.STR_DATETIME)),
                                            new XElement("creditDay", p.wCreditDay)
                                           ));
                }
            }
        }

        private void GetBorrowerSpIOURecord_F() {
            // 03_oversea_2
            __spIOUType = "F";
            if ((__agentCodeIn == null || __refNo == null || __spIOUType == null)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<spqGetUoBorrowerSpecialIouRecordResult> _result = _webApiInfo.GetUoBorrowerSpIouRecord(new GetUoXRt() { pAgentCodeIn = __agentCodeIn, pRefNo = __refNo, pCompNo = __compNo, pType = __spIOUType, pCurrCode = __currCode, pLocationGrp = __locationGrp }, ref __errMsg).ToList();

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("borrowerCName", p.wBorrower),
                                            new XElement("borrowerIOUAmount", p.wAmount),
                                            new XElement("pendingAmount", p.wOutStandingAmount),
                                            new XElement("penaltyAmount", p.wPenaltyAmt),
                                            new XElement("compCName", p.wCompName),
                                            new XElement("orgDateTime", ((DateTime)p.wOrgDate).ToString(ConstantString.STR_DATETIME)),
                                            new XElement("siteName", p.wSiteName),
                                            new XElement("refNo", p.wRefNo),
                                            new XElement("creditDay", p.wCreditDay),
                                            new XElement("daysPassed", p.wDaysPassed),
                                            new XElement("tranType", p.wTranType.Substring(0, p.wTranType.Length - 1)),
                                            new XElement("updByCName", p.wUpDByCName),
                                            new XElement("remark", p.wRemark)
                                            ));
                }
            }
        }

        private void GetIAmount() {  //account_A5
            if (string.IsNullOrEmpty(__agentCodeIn)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetUoChipTranByAgentCodeCage(new GetUoXRt() { pAgentCodeIn = __agentCodeIn, pType = "I", pDate = __date, pCurrCode = __currCode, pLocationGrp = __locationGrp }, ref __errMsg).ToList();
                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("rowId", p.RowID),
                                            new XElement("compNo", p.wCompNo),
                                            new XElement("compCName", p.wCompCName),
                                            new XElement("agentCode", p.wAgentCode),
                                            new XElement("agentCName", p.wAgentCName),
                                            new XElement("agentCodeIn", p.wAgentCodeIn),
                                            new XElement("refNo", p.wRefNo),
                                            new XElement("depositor", p.wDepositor),
                                            new XElement("tranType", p.wTranType.Last()),
                                            new XElement("amount", p.wCashChip),
                                            new XElement("curDateTime", p.wCurDateTime.ToString(ConstantString.STR_DATETIME))
                                            ));
                }
            }
        }

        //account_a6
        private void GetIAmountDetail() {
            if (__rowID == 0) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                string _iouRefNo;
                var _result = _webApiInfo.GetUoChipTranByRowID(new GetUoXRt() { pRowID = __rowID }, ref __errMsg);
                var _model = _result.FirstOrDefault();
                if (_model == null) {
                    _iouRefNo = string.Empty;
                } else {
                    _iouRefNo = string.IsNullOrEmpty(_model.wIOURefNo) == true ? "" : _model.wIOURefNo.ToString();
                }
                var _result2 = _webApiInfo.GetEIOUTranByIouRef(new GetUoXRt() { pRefNo = _iouRefNo }, ref __errMsg).ToList();
                var _eIouTranQuery = from p in _result
                                     join e in _result2 on p.wIOURefNo equals e.wRefNo
                                     select new {
                                         depositor = p.wDepositor,
                                         amount = p.wCashChip,
                                         compCName = p.wCompCName,
                                         curDateTime = p.wCurDateTime,
                                         refNo = p.wRefNo,
                                         updByCName = p.wUserName,
                                         iouCurDateTime = e.wCurDateTime,
                                         iouRefNo = p.wIOURefNo,
                                         remark = p.wRemark

                                     };



                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _eIouTranQuery.ToList().Count),
                                   from p in _eIouTranQuery.ToList()
                                   select new XElement("Data",
                                          new XElement("depositor", p.depositor),
                                          new XElement("amount", p.amount),
                                          new XElement("compCName", p.compCName),
                                          new XElement("curDateTime", p.curDateTime.ToString(ConstantString.STR_DATETIME)),
                                          new XElement("refNo", p.refNo),
                                          new XElement("updByCName", p.updByCName),
                                          new XElement("iouCurDateTime", p.iouCurDateTime.ToString(ConstantString.STR_DATETIME)),
                                          new XElement("iouRefNo", p.iouRefNo),
                                          new XElement("remark", p.remark)
                                          ));
                }


            }
        }

        private void GetBAmount() {
            //account_A7
            if (string.IsNullOrEmpty(__agentCodeIn)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetUoChipTranByAgentCodeCage(new GetUoXRt() { pAgentCodeIn = __agentCodeIn, pType = "B", pDate = __date, pCurrCode = __currCode, pLocationGrp = __locationGrp }, ref __errMsg);
                if (__pageSize != 0) {
                    _result = _result.Skip(__pageSize * (__page - 1)).Take(__pageSize).ToList();
                }

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count()),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("rowId", p.RowID),
                                            new XElement("compNo", p.wCompNo),
                                            new XElement("compCName", p.wCompCName),
                                            new XElement("agentCode", p.wAgentCode),
                                            new XElement("agentCName", p.wAgentCName),
                                            new XElement("depositor", p.wDepositor),
                                            new XElement("tranType", p.wTranType.Last()),
                                            new XElement("amount", p.wCashChip),
                                            new XElement("grpAmount", String.IsNullOrEmpty(p.wGrpTotAmt_Cash.ToString()) == true ? "null" : p.wGrpTotAmt_Cash.ToString()),
                                            new XElement("curDateTime", p.wCurDateTime.ToString(ConstantString.STR_DATETIME))
                                            ));
                }
            }
        }

        private void GetBDepositorRecord() {
            //account_A8
            if (__rowID == 0) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetUoChipTranByRowID(new GetUoXRt() { pRowID = __rowID }, ref __errMsg).ToList();

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("compNo", p.wCompNo),
                                            new XElement("compCName", p.wCompCName),
                                            new XElement("depositor", p.wDepositor),
                                            new XElement("amount", p.wCashChip),
                                            new XElement("curDateTime", p.wCurDateTime.ToString(ConstantString.STR_DATETIME)),
                                            new XElement("updBy", p.wUserName),
                                            new XElement("remark", p.wRemark)
                                           ));
                }
            }
        }

        private void GetMCapitalTran() {
            //account_A9
            if (string.IsNullOrEmpty(__agentCodeIn)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetUoCapitalTranByAgentCodeInByDate(new GetUoXRt() { pAgentCodeIn = __agentCodeIn, pType = "M", pDate = __date, pCurrCode = __currCode, pLocationGrp = __locationGrp }, ref __errMsg).ToList();

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("rowId", p.RowID),
                                            new XElement("compNo", p.wCompNo),
                                            new XElement("compCName", p.wCompCName),
                                            new XElement("tranType", p.wTranType.Last()),
                                            new XElement("amount", p.wAmount),
                                            new XElement("grpAmount", p.wGrpTotAmt),
                                            new XElement("refNo", p.wRefNo),
                                            new XElement("dayIssueInterest", String.IsNullOrEmpty(p.wDayIssueInterest.ToString()) == true ? "null" : p.wDayIssueInterest.ToString()),
                                            new XElement("curDateTime", p.wCurDateTime.ToString(ConstantString.STR_DATETIME))
                                            ));
                }
            }
        }

        private void GetMCapitalTranDtl() {
            //account_A10
            if (__rowID == 0) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetUoCapitalTranByRowID(new GetUoXRt() { pRowID = __rowID }, ref __errMsg).ToList();

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("depositor", p.wDepositor),
                                            new XElement("amount", p.wAmount),
                                            new XElement("grpAmount", p.wGrpTotAmt),
                                            new XElement("agentCName", p.wAgentCName),
                                            new XElement("compCName", p.wCompCName),
                                            new XElement("curDateTime", p.wCurDateTime.ToString(ConstantString.STR_DATETIME)),
                                            new XElement("tranType", p.wTranType.Last()),
                                            new XElement("dayIssueInterest", String.IsNullOrEmpty(p.wDayIssueInterest.ToString()) == true ? "null" : p.wDayIssueInterest.ToString()),
                                            new XElement("updBy", p.wUserName),
                                            new XElement("remark", p.wRemark)
                                     ));
                }
            }
        }

        private void GetAgentCompanyRolling() {
            //account_A11_part1
            if (string.IsNullOrEmpty(__agentCodeIn) || __yearMth.Length != 6) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<spqGetUoRollingByYearMthResult> _result = _webApiInfo.GetUoAgentRollingByYearMth(new GetUoXRt() { pAgentCodeIn = __agentCodeIn, pYear = __yearMth.Substring(0, 4), pMth = __yearMth.Substring(4, 2), pCurrCode = __currCode, pLocationGrp = __locationGrp }, ref __errMsg).ToList();

                if (_result.Count > 0) {
                    _result.Insert(0, new spqGetUoRollingByYearMthResult() {
                        wCompNo = -1,
                        wCompCName = Lang.txtTotal,
                        wRolling = _result.Sum(q => q.wRolling)
                    });
                }

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("compNo", p.wCompNo),
                                            new XElement("compCName", p.wCompCName),
                                            new XElement("amount", p.wRolling)
                                           ));
                }
            }
        }

        private void GetAgentCompanyRollWinLoss() {
            //account_A11_part2 or account_A12
            if (string.IsNullOrEmpty(__agentCodeIn) || __yearMth.Length != 6) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<spqGetUoRollingWinLossByYearMthResult> _result = _webApiInfo.GetUoRollingWinLossByYearMth(new GetUoXRt() { pAgentCodeIn = __agentCodeIn, pYearMth = __yearMth, pCompNo = __compNo, pCurrCode = __currCode, pLocationGrp = __locationGrp }, ref __errMsg);

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result.ToList()
                                    select new XElement("Data",
                                            new XElement("inDateTime", ((DateTime)p.wInDateTime).ToString(ConstantString.STR_DATETIME)),
                                            new XElement("outDateTime", ((DateTime)p.wOutDateTime).ToString(ConstantString.STR_DATETIME)),
                                            new XElement("cardCode", (string.IsNullOrEmpty(p.wCardCode) == true ? "NULL" : p.wCardCode)),
                                            new XElement("compNo", p.wCompNo),
                                            new XElement("compCName", p.wCompShortName),
                                            new XElement("agentCodeIn", p.wAgentCodeIn),
                                            new XElement("rolling", p.wRollingAmount),
                                            new XElement("winLossAmount", ((p.wCustWinLoss == 0) ? " " : p.wCustWinLoss.ToString())),
                                            new XElement("tranNo", p.wTranNo),
                                            new XElement("yearMth", p.wYearMth)
                                            ));
                }
            }
        }

        private void GetAgentCompanyRollWinLossDetail() {
            //account_A13
            if (__compNo == 0 || __yearMth.Length != 6 || string.IsNullOrEmpty(__tranNo)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {

                var _result = _webApiInfo.GetUoAgentRollWinLossDetail(new GetUoXRt() { pYearMth = __yearMth, pTranNo = __tranNo }, ref __errMsg);
                var _result2 = _webApiInfo.GetCompany(new GetCompanyRt() { pLocation = "", pCName = "" }, ref __errMsg);

                var _agentRollWinLossDtlQuery = from item in _result
                                                join item2 in _result2 on item.wCompNo equals item2.wCompNo
                                                select new {

                                                    compNo = item.wCompNo,
                                                    compShortCName = item2.wShortName,
                                                    rollDateTime = ((DateTime)item.wRollDateTime).ToString(ConstantString.STR_DATETIME),
                                                    rollingAmt = item.wRolling,
                                                    remark = item.wRemark,
                                                    tranNo = item.wTranNo,
                                                    yearMth = item.wYear + item.wMonth
                                                };

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _agentRollWinLossDtlQuery.Count()),
                                    from p in _agentRollWinLossDtlQuery.ToList()
                                    select new XElement("Data",
                                            new XElement("compNo", p.compNo),
                                            new XElement("compCName", p.compShortCName),
                                            new XElement("rollDateTime", p.rollDateTime),
                                            new XElement("rollingAmount", p.rollingAmt),
                                            new XElement("remark", (string.IsNullOrEmpty(p.remark) == true ? "NULL" : p.remark)),
                                            new XElement("tranNo", p.tranNo),
                                            new XElement("yearMth", p.yearMth)
                                            ));
                }
            }
        }

        private void GetBonusPointSummary() {
            //account_A15 upper part
            if (string.IsNullOrEmpty(__agentCodeIn) || __yearMth.Length != 6 || __bonusPtType > 1 || __bonusPtType < 0) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<spqGetUoAgentDrinkSummaryResult> _result = _webApiInfo.GetUoBonusPointSummary(new GetUoXRt() { pAgentCodeIn = __agentCodeIn, pYearMth = __yearMth, pBonusPtType = __bonusPtType, pCurrCode = __currCode, pLocationGrp = __locationGrp }, ref __errMsg).ToList();

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result.ToList()
                                    select new XElement("Data",
                                            new XElement("pointLeft", p.wBFDrink + p.wDrink - p.wExpense - p.wExpenseC),
                                            new XElement("pointCollected", p.wBFDrink),
                                            new XElement("monthPoint", p.wDrink),
                                            new XElement("compExpense", p.wExpense),
                                            new XElement("cardExpense", p.wExpenseC)
                                     ));
                }
            }
        }

        private void GetBonusPointTran() {
            //account_A15 lower part
            if (string.IsNullOrEmpty(__agentCodeIn) || __yearMth.Length != 6 || __bonusPtType > 1 || __bonusPtType < 0) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetUoExpTranByAgentCodeInYearMth(new GetUoXRt() { pAgentCodeIn = __agentCodeIn, pYearMth = __yearMth, pBonusPtType = __bonusPtType }, ref __errMsg);

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("voucherDateTime", p.wCurDateTime.Value.ToString(ConstantString.STR_DATETIME)),
                                            new XElement("voucherNo", p.wVoucherNo),
                                            new XElement("itemName", string.IsNullOrEmpty(p.wExpCName) ? p.wCName : p.wExpCName),
                                            new XElement("compCName", p.wCompCName),
                                            new XElement("cageCName", p.wCageCName),
                                            new XElement("custName", p.wCustName),
                                            new XElement("consumedPoint", p.wAmount)
                                          ));
                }
            }
        }

        private void GetCollectedBonusPoint() {
            //account_A16
            if (string.IsNullOrEmpty(__agentCodeIn) || __yearMth.Length != 6) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<spqGetUoBFExpenseResult> _result = _webApiInfo.GetUoCollectedBonusPoint(new GetUoXRt() { pAgentCodeIn = __agentCodeIn, pYearMth = __yearMth }, ref __errMsg);
                if (__bonusPtType == 0 || __bonusPtType == 1) {
                    var _compLst = _webApiInfo.GetUoCompanyByDrinkGrp(new GetUoXRt() { pDrinkGroup = __bonusPtType }, ref __errMsg);
                    _result = (from r in _result
                               join c in _compLst on r.wCompNo equals c.wCompNo
                               select r).ToList();
                }

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result.ToList()
                                    select new XElement("Data",
                                            new XElement("yearMth", ((DateTime)p.wCurDateTime).ToString("yyyy-MM")),
                                            new XElement("compCName", p.wCompCName),
                                            new XElement("collectedBonusPt", p.wAmount),
                                            new XElement("expiryPeriod", p.wExpirePeriod)
                                     ));
                }
            }
        }

        private void GetCurrMthBonusPoint() {
            //account_A17
            if (string.IsNullOrEmpty(__agentCodeIn) || __yearMth.Length != 6 || __bonusPtType > 1 || __bonusPtType < 0) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<spqGetUoCompCommDrinkDtlByAgentResult> _result = _webApiInfo.GetUoCompCommByAgent(new GetUoXRt() { pAgentCodeIn = __agentCodeIn, pYearMth = __yearMth, pCompNo = 0, pType = (__Type ?? "A"), pCurrCode = __currCode, pLocationGrp = __locationGrp }, ref __errMsg).ToList();
                var _result2 = _webApiInfo.GetUoCompanyByDrinkGrp(new GetUoXRt() { pDrinkGroup = __bonusPtType }, ref __errMsg).ToList();

                var _bonusPtDrinkGrpQuery = from item in _result
                                            join item2 in _result2 on item.wCompNo equals item2.wCompNo
                                            where item2.wDrinkGrp == __bonusPtType
                                            select new {
                                                compNo = item.wCompNo,
                                                compCName = item2.wCName,
                                                agentCode = item.wAgentCode,
                                                rollingAmt = item.wRolling,
                                                bonusPt = (item.wDrinkShare ?? 0) + (item.wDrinkNonShare ?? 0)
                                            };

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _bonusPtDrinkGrpQuery.ToList().Count),
                                    from p in _bonusPtDrinkGrpQuery.ToList()
                                    select new XElement("Data",
                                            new XElement("compCName", p.compCName),
                                            new XElement("agentCode", p.agentCode),
                                            new XElement("rollingAmount", p.rollingAmt ?? 0),
                                            new XElement("bonusPoint", p.bonusPt)
                                     ));
                }
            }
        }

        private void GetCompanyExpense() {
            //account_A18
            if (string.IsNullOrEmpty(__agentCodeIn) || __yearMth.Length != 6 || __bonusPtType > 1 || __bonusPtType < 0) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {

                var _result = _webApiInfo.GetUoCompeExpTranByAgentCodeInYearMth(new GetUoXRt() { pAgentCodeIn = __agentCodeIn, pYearMth = __yearMth, pCompNo = 0 }, ref __errMsg);
                var _result2 = _webApiInfo.GetUoCompanyByDrinkGrp(new GetUoXRt() { pDrinkGroup = __bonusPtType }, ref __errMsg);

                var _expTranQuery = from item in _result
                                    join item2 in _result2 on item.wCompNo equals item2.wCompNo
                                    where item2.wDrinkGrp == __bonusPtType
                                    select new {
                                        compNo = item.wCompNo,
                                        compCName = item2.wCName,
                                        agentCodeIn = item.wAgentCodeIn,
                                        voucherDateTime = item.wCurDateTime == null ? new DateTime(1900, 01, 01) : item.wCurDateTime,
                                        voucherNo = item.wVoucherNo,
                                        Point = item.wAmount,
                                        shopName = item.wShopName,
                                        customerName = item.wCustName,
                                        expCName = string.IsNullOrEmpty(item.wExpCName) ? item.wCName : item.wExpCName
                                    };




                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _expTranQuery.ToList().Count),
                                    from p in _expTranQuery.ToList()
                                    select new XElement("Data",
                                            new XElement("voucherDateTime", ((DateTime)p.voucherDateTime).ToString(ConstantString.STR_DATETIME)),
                                            new XElement("voucherNo", (string.IsNullOrEmpty(p.voucherNo) == true ? "NULL" : p.voucherNo)),
                                            new XElement("itemName", p.expCName),
                                            new XElement("shopName", (string.IsNullOrEmpty(p.shopName) == true ? "NULL" : p.shopName)),
                                            new XElement("compCName", p.compCName),
                                            new XElement("custName", (string.IsNullOrEmpty(p.customerName) == true ? "NULL" : p.customerName)),
                                            new XElement("consumedPoint", p.Point)
                                          ));
                }
            }
        }

        private void GetCardExpense() {
            //account_A19
            if (string.IsNullOrEmpty(__agentCodeIn) || __yearMth.Length != 6) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetUoCompeExpTranByAgentCodeInYearMth(new GetUoXRt() { pAgentCodeIn = __agentCodeIn, pYearMth = __yearMth }, ref __errMsg);
                var _result2 = _webApiInfo.GetUoCompanyByDrinkGrp(new GetUoXRt() { pDrinkGroup = __bonusPtType }, ref __errMsg).ToList();

                var _expTranQuery = from item in _result
                                    join item2 in _result2 on item.wCompNo equals item2.wCompNo
                                    where item2.wDrinkGrp == __bonusPtType
                                    select new {
                                        compNo = item.wCompNo,
                                        compCName = item2.wCName,
                                        agentCodeIn = item.wAgentCodeIn,
                                        voucherDateTime = item.wCurDateTime == null ? new DateTime(1900, 01, 01) : item.wCurDateTime,
                                        voucherNo = item.wVoucherNo,
                                        Point = item.wAmount,
                                        shopName = item.wShopName,
                                        customerName = item.wCustName,
                                        expCName = string.IsNullOrEmpty(item.wExpCName) ? item.wCName : item.wExpCName
                                    };

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _expTranQuery.ToList().Count),
                                    from p in _expTranQuery.ToList()
                                    select new XElement("Data",
                                            new XElement("voucherDateTime", ((DateTime)p.voucherDateTime).ToString(ConstantString.STR_DATETIME)),
                                            new XElement("voucherNo", p.voucherNo),
                                            new XElement("shopName", p.shopName),
                                            new XElement("itemName", p.expCName),
                                            new XElement("compCName", p.compCName),
                                            new XElement("custName", p.customerName),
                                            new XElement("consumedPoint", p.Point)
                                          ));
                }
            }
        }

        private void GetCompCommByAgent() {
            //account_A20
            if (string.IsNullOrEmpty(__agentCodeIn) || __yearMth.Length != 6) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<spqGetUoCompCommDrinkDtlByAgentResult> _result = _webApiInfo.GetUoCompCommByAgent(new GetUoXRt() { pAgentCodeIn = __agentCodeIn, pYearMth = __yearMth, pCompNo = __compNo, pType = __Type, pCurrCode = __currCode, pLocationGrp = __locationGrp }, ref __errMsg).ToList();

                if (_result.Count > 0) {
                    _result.Insert(0, new spqGetUoCompCommDrinkDtlByAgentResult() {
                        wAgentCodeIn = "-1",
                        wAgentCode = " ",
                        wAgentCName = Lang.txtTotal,
                        wRolling = _result.Sum(q => q.wRolling),
                        wComm = _result.Sum(q => q.wComm),
                        wDrinkShare = _result.Sum(q => q.wDrinkShare),
                        wDrinkNonShare = _result.Sum(q => q.wDrinkNonShare)
                    });
                }

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result.ToList()
                                    select new XElement("Data",
                                            new XElement("agentName", p.wAgentCName),
                                            new XElement("agentCode", p.wAgentCode),
                                            new XElement("agentCodeIn", p.wAgentCodeIn),
                                            new XElement("rollingAmount", p.wRolling ?? 0),
                                            new XElement("commAmount", p.wComm ?? 0),
                                            new XElement("drinkShare", p.wDrinkShare),
                                            new XElement("drinkWynn", p.wDrinkNonShare)
                                     ));
                }
            }
        }

        private void GetAgentCommByComp() {
            //account_A21
            if (string.IsNullOrEmpty(__agentCodeIn) || __yearMth.Length != 6) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                if (string.IsNullOrEmpty(__dnAgentCodeIn)) __dnAgentCodeIn = __agentCodeIn;
                List<spqGetUoAgentCommByCompResult> _result = _webApiInfo.GetUoAgentCommByComp(new GetUoXRt() { pAgentCodeIn = __agentCodeIn, pDnAgentCodeIn = __dnAgentCodeIn, pYearMth = __yearMth, pCompNo = 0, pCurrCode = __currCode, pLocationGrp = __locationGrp }, ref __errMsg).OrderByDescending(q => q.wComm).ToList();

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result.ToList()
                                    select new XElement("Data",
                                            new XElement("compCName", p.wCompCName),
                                            new XElement("commAmount", p.wComm),
                                            new XElement("compNo", p.wCompNo)
                                            ));
                }
            }
        }

        public int? GetwDaysPassed(GetIOUTranByAgentCodeCageResult q) {
            if (q.wTranType == "SR" || q.wTranType == "IR" || q.wTranType == "CIR")
                return null;
            //
            if (q.wDate == null)
                return 0;
            else
                //return DateTime.UtcNow.AddHours(8).Date.Subtract(wDate).Days + 1;
                return DateTime.UtcNow.AddHours(8).Date.Subtract((q.wCheckOutDateTime ?? q.wCurDateTime).Date).Days + 1;  // expired
        }

        private void GetIOUAmount() {
            if ((string.IsNullOrEmpty(__agentCode) && string.IsNullOrEmpty(__cardNo)) || __yearMth.Length != 6 || __compNo == 0) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetIOUTranByAgentCodeCage(new GetIOUTranByAgentCodeCageRt() { pAgentCode = __agentCode, pCompNo = __compNo, pYearMth = __yearMth }, ref __errMsg).ToList();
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
                                            new XElement("AgentCode", p.wAgentCode),
                                            new XElement("AgentCName", p.wAgentCName),
                                            new XElement("Borrower", p.wBorrower),
                                            new XElement("TranType", p.wTranType.Last()),
                                            new XElement("Amount", p.wAmount),
                                            new XElement("PendingAmount", p.wPendingAmount),
                                            new XElement("RefNo", p.wRefNo),
                                            new XElement("CreditDay", p.wCreditDay),
                                            new XElement("CurDateTime", p.wCurDateTime.ToString(ConstantString.STR_DATETIME)),
                                            new XElement("DaysPassed", GetwDaysPassed(p)/*p.wDaysPassed*/)
                                            ));
                }
            }
        }

        private void GetRolling() {
            if ((string.IsNullOrEmpty(__agentCode) && string.IsNullOrEmpty(__cardNo)) || __yearMth.Length != 6 || __compNo == 0) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetRollTranDtlByAgentCodeCage(new GetRollTranDtlByAgentCodeCageRt() { pAgentCode = __agentCode, pCompNo = __compNo, pYearMth = __yearMth }, ref __errMsg).ToList();

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("CompNo", p.wCompNo),
                                            new XElement("CompCName", p.wCageCName),
                                            new XElement("AgentCode", p.wAgentCode),
                                            new XElement("AgentCName", p.wCName),
                                            new XElement("YearMth", p.wPeriodCodeIn.Split("_".ToCharArray(), StringSplitOptions.RemoveEmptyEntries)[1]),
                                            new XElement("Rolling", p.wRolling),
                                            new XElement("TranBal", p.wRollTranRolling),
                                            new XElement("DailyBal", p.wDailyBal),
                                            new XElement("MthBal", p.wMthBal),
                                            new XElement("CurDateTime", p.wRollDateTime.ToString(ConstantString.STR_DATETIME))
                                            ));
                }
            }
        }

        private void GetExpAmount() {
            if ((string.IsNullOrEmpty(__agentCode) && string.IsNullOrEmpty(__cardNo)) || __yearMth.Length != 6 || __compNo == 0) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetExpTranByAgentCodeCage(new GetExpTranByAgentCodeCageRt() { pAgentCode = __agentCode, pCompNo = __compNo, pCageCodeIn = __cageCodeIn, pYearMth = __yearMth }, ref __errMsg).ToList();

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
                                            new XElement("CageCodeIn", p.wCageCodeIn),
                                            new XElement("CageCName", p.wCageCName),
                                            new XElement("AgentCode", p.wAgentCode),
                                            new XElement("AgentCName", p.wAgentCName),
                                            new XElement("YearMth", p.wPeriodCodeIn.Split("_".ToCharArray(), StringSplitOptions.RemoveEmptyEntries)[1]),
                                            new XElement("Amount", p.wAmount),
                                            new XElement("ExpDesc", p.wExpCName + p.wExpDesc),
                                            new XElement("CurDateTime", p.wCurDateTime.Value.ToString(ConstantString.STR_DATETIME))
                                            ));
                }
            }
        }

        private void GetBFDrinkAmount() {

            if ((string.IsNullOrEmpty(__agentCode) && string.IsNullOrEmpty(__cardNo)) || __yearMth.Length != 6 || __compNo == 0) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                string wAgentCodeIn = string.Empty;
                if (!string.IsNullOrEmpty(__agentCode))
                    wAgentCodeIn = _webApiInfo.GetAgentByCode(new GetAgentByCodeRt() { pAgentCode = __agentCode, pLineGrp = "" }, ref __errMsg).Select(q => q.wAgentCodeIn).FirstOrDefault();
                else
                    wAgentCodeIn = _webApiInfo.GetAgentBySmartCard(new GetAgentBySmartCardRt() { pCardNo = __cardNo }, ref __errMsg).Select(q => q.wAgentCodeIn).FirstOrDefault();

                var _result = _webApiInfo.GetBFExpense(new GetBFExpenseRt() { pLineGrp = "", pCompNo = __compNo, pCageCodeIn = __cageCodeIn, pAgentCodeIn = wAgentCodeIn, pYearMth = __yearMth, pItemGrp = "DRINK", pExcludeCurMthEnd_InstSettle = "N", pIsSHRMode = "N", pLocation = "" }, ref __errMsg);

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
                                            new XElement("CageCodeIn", p.wCageCodeIn),
                                            new XElement("CageCName", p.wCageCName),
                                            new XElement("AgentCode", p.wAgentCode),
                                            new XElement("AgentCName", p.wAgentCName),
                                            new XElement("YearMth", p.wYearMth),
                                            new XElement("ExpiryYearMth", p.wExpirePeriod),
                                            new XElement("Amount", p.wAmount),
                                            new XElement("OutstandingAmount", p.wOutstandAmt),
                                            new XElement("Remark", p.wRemark)
                                            ));
                }
            }
        }

        private void GetCommDrinkAmount() {
            if ((string.IsNullOrEmpty(__agentCode) && string.IsNullOrEmpty(__cardNo)) || __yearMth.Length != 6 || __compNo == 0) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetAgentCommDrinkDtlByAgentCode(new GetAgentCommDrinkDtlByAgentCodeRt() { pAgentCode = __agentCode, pCompNo = __compNo, pYearMth = __yearMth }, ref __errMsg).ToList();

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
                                            new XElement("AgentCode", p.wAgentCode),
                                            new XElement("AgentCName", p.wAgentCName),
                                            new XElement("Rolling", p.wRolling),
                                            new XElement("DrinkShare", p.wDrinkShare),
                                            new XElement("DrinkNonShare", p.wDrinkNonShare),
                                            new XElement("Comm", p.wComm)
                                            ));
                }
            }
        }

        private void GetCardRight() {
            if (string.IsNullOrEmpty(__cardNo)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetAgentCardByCardNo(new GetAgentCardByCardNoRt() { pCardNo = __cardNo }, ref __errMsg).ToList();

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("AgentCode", __agentCode),
                                            new XElement("ShowComm", p.wShowComm),
                                            new XElement("ShowDeposit", p.wShowDeposit),
                                            new XElement("ShowDepositCard", p.wShowDepositCard),
                                            new XElement("ShowDrink", p.wShowDrink),
                                            new XElement("ShowExp", p.wShowExp),
                                            new XElement("ShowIOU", p.wShowIOU),
                                            new XElement("ShowIOU_DnLv", p.wShowIOU_DnLv),
                                            new XElement("ShowRoll", p.wShowRoll),
                                            new XElement("ShowRoll_DnLv", p.wShowRoll_DnLv)
                                            ));
                }
            }
        }

        private void GetAgentCardList() {
            var _result = _webApiInfo.GetActiveAgentCard(null, ref __errMsg).ToList();

            if (!string.IsNullOrEmpty(__agentCode)) {
                _result = _result.Where(q => q.wAgentCode.Equals(__agentCode)).ToList();
                if (this._webApiInfo.GetAgentByCode(new GetAgentByCodeRt() { pAgentCode = __agentCode, pLineGrp = "" }, ref __errMsg).Count() == 0) {
                    __errCode = 2;
                    __errMsg = "Agent Code Not Exists";
                }
            }
            if (!string.IsNullOrEmpty(__cardNo))
                _result = _result.Where(q => q.wCardNo.Equals(__cardNo)).ToList();

            if (__errCode == 0) {
                __responseXml = new XElement("result",
                                new XElement("Code", __errCode),
                                new XElement("Msg", "Success"),
                                new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                new XElement("Count", _result.Count),
                                from p in _result
                                select new XElement("Data",
                                        new XElement("AgentCode", p.wAgentCode),
                                        new XElement("CardNo", p.wCardNo),
                                        new XElement("CardType", p.wCardType)
                                        ));

            }
        }

        private void GetVwTable() {
            var _result = _webApiInfo.GetTable(new GetTableRt() { pStatus = "O", pPageNumber = 1, pPageSize = int.MaxValue }, ref __errMsg);

            var _q = from tbl in _result
                     group tbl by new { tbl.wCompNo, tbl.wCompCName } into grp
                     select new {
                         wCompNo = grp.Key.wCompNo,
                         wCompCName = grp.Key.wCompCName,
                         wOccupied = grp.Count(q => q.wUsagedStatus.Equals("OCCUPIED")),
                         wBooked = grp.Count(q => q.wUsagedStatus.Equals("BOOKED")),
                         wAvailable = grp.Count(q => q.wUsagedStatus.Equals("EMPTY"))
                     };

            if (__errCode == 0) {
                __responseXml = new XElement("result",
                                new XElement("Code", __errCode),
                                new XElement("Msg", "Success"),
                                new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                new XElement("Count", _q.Count()),
                                from p in _q
                                select new XElement("Data",
                                        new XElement("CompNo", p.wCompNo),
                                        new XElement("CompCName", p.wCompCName),
                                        new XElement("Occupied", p.wOccupied),
                                        new XElement("Booked", p.wBooked),
                                        new XElement("Available", p.wAvailable)
                                        ));

            }
        }

        private void GetUoCurIOURollList() {
            //account_B

            if (string.IsNullOrEmpty(__agentCode)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetUoIouRollList(new GetUoXRt() { pAgentCode = __agentCode, pCurrCode = __currCode, pLocationGrp = __locationGrp }, ref __errMsg).ToList();
                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("compNo", p.wCompNo),
                                            new XElement("compCname", p.wCompCName),
                                            new XElement("agentCodeIn", p.wAgentCodeIn),
                                            new XElement("agentCode", p.wAgentCode),
                                            new XElement("iouAmount", String.IsNullOrEmpty(p.wIOUAmount.ToString()) == true ? "null" : p.wIOUAmount.ToString()),
                                            new XElement("rollingAmount", String.IsNullOrEmpty(p.wRollingAmount.ToString()) == true ? "null" : p.wRollingAmount.ToString())
                                            ));

                }
            }
        }

        private void GetUoSubAgentIncome() {
            //account_C

            if (string.IsNullOrEmpty(__agentCode)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetUoSubAgentIncome(new GetUoXRt() { pAgentCode = __agentCode, pCurrCode = __currCode, pLocationGrp = __locationGrp }, ref __errMsg).ToList();
                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("drinkShare", p.wDrinkShare),
                                            new XElement("drinkNonShare", p.wDrinkNonShare),
                                            new XElement("comm", p.wComm),
                                            new XElement("iouAmount", p.wIOUAmount),
                                            new XElement("rolling", p.wRolling),
                                            new XElement("subPen", p.wSubIOUPenalty),
                                            new XElement("subIouY", p.wSpSubIOUAmountY),
                                            new XElement("subIouF", p.wSpSubIOUAmountF)
                                            ));
                }
            }
        }

        private void GetUoSubAgentInfo() {
            //account_C1.1

            if (string.IsNullOrEmpty(__agentCode) && string.IsNullOrEmpty(__agentCodeIn)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                if (string.IsNullOrEmpty(__agentCodeIn)) {
                    __agentCodeIn = this._webApiInfo.GetAgentByCode(new GetAgentByCodeRt() { pAgentCode = __agentCode, pLineGrp = "" }, ref __errMsg).FirstOrDefault().wAgentCodeIn;
                }
                var _result = _webApiInfo.GetUoSubAgentInfo(new GetUoXRt() { pAgentCodeIn = __agentCodeIn, pSearchKey = __searchKey.Trim(), pOrderKey = __orderKey }, ref __errMsg);
                if (__pageSize != 0) {
                    _result = _result.Skip(__pageSize * (__page - 1)).Take(__pageSize).ToList();
                }
                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("agentCName", p.wAgentCName),
                                            new XElement("agentCode", p.wAgentCode),
                                            new XElement("agentCodeIn", p.wAgentCodeIn),
                                            new XElement("tel", p.wTel),
                                            new XElement("iouCreditAmt", p.wCreditAmt),
                                            new XElement("createDate", p.wCreateDate.Value.ToString(ConstantString.STR_DATE)),
                                            new XElement("iouAmt", p.wIOUAmt ?? 0),
                                            new XElement("rollingAmt", p.wRollingAmt ?? 0)
                                            ));
                }
            }
        }

        private void GetUoSubAgentInfoDtl() {
            if (string.IsNullOrEmpty(__agentCodeIn)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetUoSubAgentInfoDtl(new GetUoXRt() { pAgentCodeIn = __agentCodeIn, pLocation = "macau" }, ref __errMsg).ToList();
                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("agentCName", p.wAgentCName),
                                            new XElement("idno", p.wIDNo),
                                            new XElement("sex", p.wSex),
                                            new XElement("nationality", p.wNationality),
                                            new XElement("tel", p.wTel),
                                            new XElement("telSMS", p.wTelSMS),
                                            new XElement("telRoll", p.wTelSMS_Roll),
                                            new XElement("createDate", p.wCreateDate.ToString(ConstantString.STR_DATE)),
                                            new XElement("totalCredit", Convert.ToDecimal(p.wCreditAmt) + (p.wCapitalAmt ?? 0) + (p.wMthInterestAmt ?? 0)),
                                            new XElement("iouCreditAmt", p.wCreditAmt),
                                            new XElement("capitalAmt", p.wCapitalAmt),
                                            new XElement("mthInterestAmt", p.wMthInterestAmt),
                                            new XElement("totalCreditY", p.wCreditY_Type == "1" ? Lang.txtCommon : p.wCreditAmtY.ToString()),
                                            new XElement("totalCreditF", p.wCreditF_Type == "1" ? Lang.txtCommon : p.wCreditAmtF.ToString()),
                                            new XElement("amtF", p.wSIOUAmtF ?? 0),
                                            new XElement("amtY", p.wSIOUAmtY ?? 0),
                                            new XElement("latest3MthRolling", p.wLatest3MthRolling),
                                            new XElement("last1Rolling", p.wLast1Rolling),
                                            new XElement("last2Rolling", p.wLast2Rolling),
                                            new XElement("last3Rolling", p.wLast3Rolling),
                                            new XElement("iouAmt", p.wIOUAmt ?? 0),
                                            new XElement("iouAmtDesc", p.wIOUAmtDesc ?? string.Empty),
                                            new XElement("iouAmtF", (p.wSIOUAmtF ?? 0) > 0 ? p.wSIOUAmtF.Value.ToString() : ""),
                                            new XElement("iouAmtFDesc", p.wSIOUAmtFDesc ?? string.Empty),
                                            new XElement("iouAmtY", (p.wSIOUAmtY ?? 0) > 0 ? p.wSIOUAmtY.Value.ToString() : ""),
                                            new XElement("iouAmtYDesc", p.wSIOUAmtYDesc ?? string.Empty),
                                            new XElement("iouAmtC", p.wSIOUAmtC ?? 0),
                                            new XElement("iouHeaderF", (p.wSIOUAmtF ?? 0) > 0 ? "(" + Lang.txtForeign + ")" : ""),
                                            new XElement("iouHeaderY", (p.wSIOUAmtY ?? 0) > 0 ? "(" + Lang.GrpOperate + ")" : ""),
                                            new XElement("totalIOUAmt", (p.wIOUAmt ?? 0) + (p.wSIOUAmtF ?? 0) + (p.wSIOUAmtY ?? 0))
                                            ));
                }
            }
        }

        private void GetUoAgentIDCopy() {
            //account_C2 Part B

            if (string.IsNullOrEmpty(__agentCodeIn)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _c = _webApiInfo.GetAgentPhotoByAgentCodeIn(new GetUoXRt() { pAgentCodeIn = __agentCodeIn }, ref __errMsg).FirstOrDefault();
                if (_c != null) {
                    if (_c.wIDCopy != null) {
                        Response.ContentType = "Image/jpg";
                        Response.OutputStream.Write(_c.wIDCopy.ToArray(), 0, _c.wIDCopy.Length);
                        Response.OutputStream.Flush();
                        Response.End();
                    }
                }
            }
        }

        private void GetUoAgentTree() {
            if (string.IsNullOrEmpty(__agentCodeIn) || string.IsNullOrEmpty(__dnAgentCodeIn) || __yearMth.Length != 6) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetUoAgentTree(new GetUoXRt() { pAgentCodeIn = __agentCodeIn, pYearMth = __yearMth, pDnAgentCodeIn = __dnAgentCodeIn }, ref __errMsg).ToList();

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("agentCode", p.wAgentCode),
                                            new XElement("agentCName", p.wAgentCName),
                                            new XElement("shareGroup", p.wShareGrp)
                                            ));
                }
            }
        }

        private void getUoRollingByAgent() {
            if (string.IsNullOrEmpty(__agentCodeIn) || __yearMth.Length != 6) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetUoRollingByAgent(new GetUoXRt() { pAgentCodeIn = __agentCodeIn, pYearMth = __yearMth, pType = __Type, pCompNo = __compNo, pCurrCode = __currCode, pLocationGrp = __locationGrp }, ref __errMsg).ToList();
                _result = _result.Where(q => q.wAgentCodeIn != __agentCodeIn).ToList();

                if (_result.Count > 0) {
                    _result.Insert(0, new spqGetUoRollingByAgentResult() {
                        wAgentCode = "Total",
                        wAgentCodeIn = "-1",
                        wCName = Lang.txtTotal,
                        wRolling = _result.Sum(q => q.wRolling)
                    });
                }

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("agentCode", p.wAgentCode),
                                            new XElement("agentCName", p.wCName),
                                            new XElement("agentCodeIn", p.wAgentCodeIn),
                                            new XElement("rollingAmount", p.wRolling)
                                            ));
                }
            }
        }

        private void getUoAgentCardBal() {
            if (string.IsNullOrEmpty(__agentCodeIn)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                decimal _result = _webApiInfo.GetUoAgentCardBal(new GetUoXRt() { pAgentCodeIn = __agentCodeIn }, ref __errMsg);

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", 1),
                                        new XElement("Data",
                                            new XElement("amount", _result.ToString("0.000000"))
                                            ));
                }
            }
        }

        private void getUoAgentCodeIn() {
            if (string.IsNullOrEmpty(__agentCode) && string.IsNullOrEmpty(__cardNo)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                string _usingCode = __agentCode;
                string _type = "A";

                if (string.IsNullOrEmpty(__agentCode)) {
                    _usingCode = __cardNo;
                    _type = "C";
                }
                string _result = _webApiInfo.GetUoAgentCodeIn(new GetUoXRt() { pAgentCode = _usingCode, pType = _type }, ref __errMsg);

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", string.IsNullOrEmpty(_result) ? 0 : 1),
                                        new XElement("Data",
                                            new XElement("agentCodeIn", _result)
                                            ));
                }
            }
        }

        private void getUoCustWinLoss() {
            if (string.IsNullOrEmpty(__agentCodeIn) || __date == null) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetUoCusWinLoss(new GetUoXRt() { pAgentCodeIn = __agentCodeIn, pDate = __date, pCurrCode = __currCode, pLocationGrp = __locationGrp }, ref __errMsg).ToList();

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("custName", p.wCustName),
                                            new XElement("compCName", p.wCompCName),
                                            new XElement("inDateTime", p.wRealStartTime.Value.ToString(ConstantString.STR_DATEMINUTE)),
                                            new XElement("endDateTime", p.wRealEndTime == null ? "" : p.wRealEndTime.Value.ToString(ConstantString.STR_DATEMINUTE)),
                                            new XElement("amount", p.wWinLoss)
                                            ));
                }
            }
        }

        private void getUoCompLst() {
            var _result = this._webApiInfo.GetCompany(new GetCompanyRt() { pCName = "", pLocation = "" }, ref __errMsg).Where(q => q.wStatus == 'A' && q.wNotForRolling == 0).OrderBy(q => q.wSortSeq).ToList();
            _result.Insert(0, new GetCompanyResult() { RowID = 0, wCompNo = 0, wCName = Lang.CompanyGroup });

            if (__errCode == 0) {
                __responseXml = new XElement("result",
                                new XElement("Code", __errCode),
                                new XElement("Msg", "Success"),
                                new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                new XElement("Count", _result.Count),
                                from p in _result
                                select new XElement("Data",
                                        new XElement("compNo", p.wCompNo),
                                        new XElement("compCName", p.wCName)
                                        ));
            }
        }

        private void getUoAgentTranferTo() {
            if (string.IsNullOrEmpty(__agentCodeIn) || __date == null) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetUOAgentTranferTo(new GetUOAgentTranferToRt() { pAgentCodeIn = __agentCodeIn, pLatestMonth = __noMonth }, ref __errMsg).ToList();

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("agentCode", p.wAgentCode),
                                            new XElement("compCName", p.wAgentCName)
                                            ));
                }
            }
        }
    }
}