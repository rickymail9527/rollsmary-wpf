using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Web.Helpers;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.Web.Api_For_VLine {
    public partial class GetData : System.Web.UI.Page {


        //Data.Infos.Base.BaseInfo _baseInfo = new Data.Infos.Base.BaseInfo();
        Data.Infos.WebApi.WebApiInfo _webApiInfo = new Data.Infos.WebApi.WebApiInfo();
        ApiUtil _util = new ApiUtil();

        NameValueCollection __valCollect;
        XElement __responseXml = new XElement("Empty");

        string __systemId = string.Empty;
        string __licenseKey = string.Empty;
        string __apiName = string.Empty;
        string __agentCode = string.Empty;
        string __agentName = string.Empty;
        string __cardNo = string.Empty;
        string __yearMth = string.Empty;
        string __yearMonth = string.Empty;
        string __isChildAgentIncluded = "N";
        string __subAgentCode = string.Empty;
        string __acsid = string.Empty;
        int __result = -1;
        int __pageSize = 0;
        int __pageNo = 1;
        string __agentCodeIn = string.Empty;
        int __compNo = 0;
        int __hallId = 0;
        string __dept = string.Empty;
        decimal __amount;
        bool __hasAmount = false;
        DateTime __expDateTime = DateTime.MinValue;
        int __drinkGrp = 0;
        string __expType = string.Empty;
        DateTime __fDate = DateTime.MinValue;
        DateTime __tDate = DateTime.MinValue;
        DateTime __startTime = DateTime.MinValue;
        DateTime __endTime = DateTime.MinValue;
        string __year = string.Empty;
        string __season = string.Empty;
        string __consumptionType = string.Empty;

        int? __errCode = 0;
        string __errMsg = string.Empty;


        protected void Page_Load(object sender, EventArgs e) {
            DateTime __startCallDate = DateTime.Now;
            WebApiLogUtil _logUtil = new WebApiLogUtil();
            if (!IsPostBack) {
                try {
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
                    if (__valCollect["subAgent"] is string) __subAgentCode = __valCollect["subAgent"].ToString();
                    if (__valCollect["pageSize"] is string) int.TryParse(__valCollect["pageSize"].ToString(), out __pageSize);
                    if (__valCollect["pageNo"] is string) int.TryParse(__valCollect["pageNo"].ToString(), out __pageNo);
                    if (__valCollect["cardNo"] is string) __cardNo = __valCollect["cardNo"].ToString();
                    if (__valCollect["yearMth"] is string) __yearMth = __valCollect["yearMth"].ToString();
                    if (__valCollect["yearMonth"] is string) __yearMonth = __valCollect["yearMonth"].ToString();
                    if (__valCollect["compNo"] is string) int.TryParse(__valCollect["compNo"].ToString(), out __compNo);
                    if (__valCollect["isChildAgentIncluded"] is string) __isChildAgentIncluded = __valCollect["isChildAgentIncluded"].ToString();
                    if (__valCollect["dept"] is string) __dept = __valCollect["dept"].ToString();
                    if (__valCollect["amount"] is string) __hasAmount = decimal.TryParse(__valCollect["amount"].ToString(), out __amount);
                    if (__valCollect["expDateTime"] is string) DateTime.TryParse(__valCollect["expDateTime"].ToString(), out __expDateTime);
                    if (__valCollect["drinkGrp"] is string) int.TryParse(__valCollect["drinkGrp"].ToString(), out __drinkGrp);
                    if (__valCollect["expType"] is string) __expType = __valCollect["expType"].ToString();
                    if (__valCollect["agentCodeIn"] is string) __agentCodeIn = __valCollect["agentCodeIn"].ToString();
                    if (__valCollect["CapitalAmount"] is string) __hasAmount = decimal.TryParse(__valCollect["CapitalAmount"].ToString(), out __amount);
                    if (__valCollect["fromDate"] is string) DateTime.TryParse(__valCollect["fromDate"].ToString(), out __fDate);
                    if (__valCollect["toDate"] is string) DateTime.TryParse(__valCollect["toDate"].ToString(), out __tDate);
                    if (__valCollect["year"] is string) __year = __valCollect["year"].ToString();
                    if (__valCollect["season"] is string) __season = __valCollect["season"].ToString();
                    if (__valCollect["acsid"] is string) __acsid = __valCollect["acsid"].ToString();
                    if (__valCollect["result"] is string) int.TryParse(__valCollect["result"].ToString(), out __result);
                    if (__valCollect["agentName"] is string) __agentName = __valCollect["agentName"].ToString();
                    if (__valCollect["startTime"] is string) DateTime.TryParse(__valCollect["startTime"].ToString(), out __startTime);
                    if (__valCollect["endTime"] is string) DateTime.TryParse(__valCollect["endTime"].ToString(), out __endTime);
                    if (__valCollect["hallId"] is string) int.TryParse(__valCollect["hallId"].ToString(), out __hallId);
                    if (__valCollect["consumptionType"] is string) __consumptionType = __valCollect["consumptionType"].ToString();

                    //WriteApiLogRt _log = new WriteApiLogRt() {
                    //    pSrc = "V",
                    //    pTranType = "I",
                    //    pApiName = __apiName,
                    //    pQueryStr = SysUtil.Decrpt_And_ConvertToString(Request.RawUrl, false),
                    //    pPostData = Request.RawUrl,
                    //    pFailCnt = 0,
                    //    pStatus = "O",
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
                            case "agentLst":
                                GetAgentList();
                                break;
                            case "agentSummary":
                                GetAgentSummary();
                                break;
                            case "iouSummary":
                                GetIouSummary();
                                break;
                            case "CageIOUDetail":
                                GetCageIOUDetail();
                                break;
                            case "AgentIOUDetail":
                                GetAgentIOUDetail();
                                break;
                            case "rollingSummary":
                                GetRollingSummary();
                                break;
                            case "cageRollingDtl":
                                GetCageRollingDtl();
                                break;
                            case "rollingTranDtl":
                                GetRollingTranDtl();
                                break;
                            case "winlossLst":
                                GetWinlossLst();
                                break;
                            case "expenseLst":
                                GetExpenseLst();
                                break;
                            case "chipDepositSummary":
                                GetChipDepositSummary();
                                break;
                            case "chipDepositDetail":
                                GetChipDepositDetail();
                                break;
                            case "syncLog":
                                GetSyncLog();
                                break;
                            case "syncLogUpdate":
                                GetSyncLogUpdate();
                                break;
                            case "masterCodeLookup":
                                GetMasterCodeLookup();
                                break;
                            case "importAgent":
                                importAgent();
                                break;
                            case "importAuth":
                                importAuth();
                                break;
                            case "agentCodeIn":
                                GetAgentCodeIn();
                                break;
                            case "resync":
                                ReSyncTran();
                                break;
                            case "loan":
                                GetAgentLoan();
                                break;
                            case "rolling":
                                GetAgentRolling();
                                break;
                            case "consumption":
                                GetAgentConsumption();
                                break;
                            case "depositCard":
                                GetAgentDepositCard();
                                break;
                            case "depositTicket":
                                GetAgentDepositReceipt();
                                break;
                            case "scenes":
                                GetAgentScene();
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
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                        new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName)
                                        );
                    }

                    //_log.pResponse = __responseXml.ToString();
                    ////__wcfSync.InserteAPILog(_log);
                    //_webApiInfo.WriteApiLog(_log, ref __errCode, ref __errMsg);

                    //Log
                    _logUtil.LogApi("API_VLine", "GetData", __apiName, __startCallDate, __valCollect, __responseXml);
                    Response.Write(__responseXml.ToString());
                } catch (Exception ex) {
                    string _responseStr = "[Err]" + ex.Message + "\r\n" + ex.StackTrace + "\r\n";
                    Response.Write(string.Format("{0}\t{1}\r\n{2}\r\n\r\n", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME), "", _responseStr));
                    _logUtil.LogApi("API_VLine", "GetData", __apiName, __startCallDate, __valCollect, string.Empty, ex);
                }
            }
        }

        //Agent List
        /// <summary>
        /// Agent List
        /// </summary>
        private void GetAgentList() {
            try {
                string _showDtl = "N";
                if (__valCollect["showDtl"] is string) _showDtl = __valCollect["showDtl"].ToString();

                List<GetVLineAgentListResult> _result = _webApiInfo.GetVLineAgentList(
                    new GetVLineAgentListRt() {
                        pAgentCode = __agentCode,
                        pShowDtl = _showDtl,
                        bPageSize = __pageSize,
                        bPageNum = __pageNo
                    }
                        , ref __errMsg);
                if (__errCode == 0) {
                    __responseXml =
                        new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("acsid", p.wAgentCodeIn),
                                            new XElement("agentCode", p.wAgentCode),
                                            new XElement("agentName", p.wCName),
                                            new XElement("createDt", p.wCreateDate),
                                            new XElement("nationality", p.wNationality),
                                            new XElement("passport", p.wIDNo),
                                            new XElement("sex", p.wSex),
                                            new XElement("tel", p.wTel),
                                            new XElement("type", p.wType),
                                            new XElement("RecordCount", p.wRecordCount)
                                            ),
                                   new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName));
                }

            } catch (Exception ex) {
                // Response.Write(ex.Message);
                __errCode = 2;
                __errMsg = ex.Message;
            }
        }

        //Auth Summary
        /// <summary>
        /// Auth Summary
        /// </summary>
        private void GetAgentSummary() {
            if (string.IsNullOrEmpty(__agentCode)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided, agentCode=" + __agentCode ?? string.Empty;
            } else {
                try {
                    if (__errCode == 0) {
                        List<GetVLineAgentSummaryResult> _result = _webApiInfo.GetVLineAgentSummary(
                            new GetVLineAgentSummaryRt() {
                                pAgentCode = __agentCode,
                                pSubAgentCode = __subAgentCode,
                                pYearMonth = __yearMth
                            }, ref __errMsg);

                        if (_result != null && _result.Count > 0) {
                            string _agentCodeIn = _result.Select(q => q.wAgentCodeIn).FirstOrDefault();

                            __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                        new XElement("Count", _result.Count),
                                        new XElement("Data",
                                            new XElement("agentCodeIn", _agentCodeIn),
                                            new XElement("totalIou", _result.Sum(q => q.wPersonalAmtHKD + q.wSubAmtHKD) ?? 0),
                                            new XElement("personalIou", _result.Sum(q => q.wPersonalAmtHKD) ?? 0),
                                            new XElement("subIou", _result.Sum(q => q.wSubAmtHKD) ?? 0),
                                            new XElement("rollingAmount", _result.Sum(q => q.wPersonalRoll) ?? 0),
                                            new XElement("dnRollingAmount", _result.Sum(q => q.wSubRoll) ?? 0),
                                            from p in _result
                                            select new XElement("currencyData",
                                                    new XElement("currency", p.wCurrCode),
                                                    new XElement("totalIou", p.wPersonalAmt + p.wSubAmt),
                                                    new XElement("personalIou", p.wPersonalAmt),
                                                    new XElement("subIou", p.wSubAmt),
                                                    new XElement("rollingAmount", p.wPersonalRoll),
                                                    new XElement("dnRollingAmount", p.wSubRoll)
                                                )),
                                       new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName));
                        }
                    }
                } catch (Exception ex) {
                    __errCode = 2;
                    __errMsg = ex.InnerException.Message;
                }
            }
        }

        //IouSummary
        /// <summary>
        /// IouSummary
        /// </summary>
        private void GetIouSummary() {
            //authCode
            //if (string.IsNullOrEmpty(__authCode)) {
            //    __errCode = 2;
            //    __errMsg = "Invalid parameter(s) provided, authCode=" + __authCode ?? string.Empty;
            //}
            //else {
            List<GetVLineIouSummaryResult> _result = _webApiInfo.GetVLineIouSummary(
                new GetVLineIouSummaryRt() {
                    pAgentCode = __agentCode,
                    bPageSize = __pageSize,
                    bPageNum = __pageNo
                }, ref __errMsg);
            if (__errCode == 0) {
                var _resultAgent = _result.Select(i => new { i.wAgentCode, i.wCompNo, i.wAmountHKD }).Distinct();

                __responseXml = new XElement("result",
                          new XElement("Code", __errCode),
                          new XElement("Msg", "Success"),
                          new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                          new XElement("Count", _result.Count),
                          from p in _resultAgent
                          select new XElement("Data",
                                  new XElement("agentCode", p.wAgentCode),
                                  new XElement("compno", p.wCompNo),
                                  new XElement("iouAmount", p.wAmountHKD),
                                  from d in _result.Where(q => q.wAgentCode == p.wAgentCode && q.wCompNo == p.wCompNo)
                                  select new XElement("currencyData",
                                    new XElement("currency", d.wCurrCode),
                                    new XElement("amount", d.wAmount)
                                    )
                            ),
                          new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName));
            }

        }

        //CageIOUDetail
        /// <summary>
        /// CageIOUDetail
        /// </summary>
        private void GetCageIOUDetail() {
            try {
                if (__compNo == 0) {
                    __errCode = 2;
                    __errMsg = "Invalid parameter(s) provided,compNo=" + __compNo;
                } else {

                    List<GetVLineCageIOUDetailResult> _result = _webApiInfo.GetVLineCageIOUDetail(
                        new GetVLineCageIOUDetailRt() {
                            pCompNo = __compNo,
                            pPageSize = __pageSize,
                            pPageNum = __pageNo
                        }, ref __errMsg);
                    if (__errCode == 0) {
                        __responseXml =
                            new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("acsid", p.RowID),
                                                new XElement("agentCode", p.wAgentCode),
                                                new XElement("customer", p.wBorrower),
                                                new XElement("currency", p.wCurrCode),
                                                new XElement("amount", p.wAmount),
                                                new XElement("dt", p.wCurDateTime.ToString(ConstantString.STR_DATETIME_LONG)),
                                                new XElement("refNo", p.wRefNo),
                                                new XElement("creditDay", p.wCreditDay),
                                                new XElement("dayPassed", p.wDayPassed),
                                                new XElement("iouType", p.wIOUType),
                                                new XElement("Status", p.wStatus),
                                                new XElement("RecordCount", p.wRecordCount)
                                                ),
                                       new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName));
                    }


                }
            } catch (Exception ex) {
                __errCode = 2;
                __errMsg = ex.Message;
            }
        }

        //AuthIOUDetail
        /// <summary>
        /// AuthIOUDetail
        /// </summary>
        private void GetAgentIOUDetail() {
            try {
                DateTime? _fromDate;
                DateTime? _toDate;
                if (__fDate == DateTime.MinValue) _fromDate = null; else _fromDate = __fDate;
                if (__tDate == DateTime.MinValue) _toDate = null; else _toDate = __tDate;

                List<GetVLineAgentIOUDetailResult> _result = _webApiInfo.GetVLineAgentIOUDetail(
                        new GetVLineAgentIOUDetailRt() {
                            pAgentCode = __agentCode,
                            pFromDate = _fromDate,
                            pToDate = _toDate,
                            bPageSize = __pageSize,
                            bPageNum = __pageNo
                        }, ref __errMsg);
                if (__errCode == 0) {
                    __responseXml =
                        new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("acsid", p.RowID),
                                            new XElement("agentCode", p.wAgentCode),
                                            new XElement("customer", p.wBorrower),
                                            new XElement("currency", p.wCurrCode),
                                            new XElement("amount", p.wAmount),
                                            new XElement("outstanding", p.wOutstanding),
                                            new XElement("dt", p.wCurDateTime.ToString(ConstantString.STR_DATETIME_LONG)),
                                            new XElement("refNo", p.wRefNo),
                                            new XElement("creditDay", p.wCreditDay),
                                            new XElement("dayPassed", p.wDayPassed),
                                            new XElement("iouType", p.wIOUType),
                                            new XElement("Status", p.wStatus == 'O' ? 'A' : 'T'),
                                            new XElement("RecordCount", p.wRecordCount)
                                            ),
                                   new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName));
                }
            } catch (Exception ex) {
                __errCode = 2;
                __errMsg = ex.Message;
            }
        }

        //RollingSummary
        /// <summary>
        /// RollingSummary
        /// </summary>
        private void GetRollingSummary() {
            try {
                //if (!string.IsNullOrEmpty(__yearMth) && __yearMth.Trim().Length != 6) {
                //    __errCode = 2;
                //    __errMsg = "Invalid parameter(s) provided,yearMth=" + __yearMth ?? string.Empty;
                //}
                //else {

                List<GetVLineRollingSummaryResult> _result = _webApiInfo.GetVLineRollingSummary(
                        new GetVLineRollingSummaryRt() {
                            pAgentCode = __agentCode,
                            pYearMonth = __yearMth,
                            bPageSize = __pageSize,
                            bPageNum = __pageNo
                        }, ref __errMsg);
                if (__errCode == 0) {
                    var _resultCage = _result.Select(i => new { i.wCompNo, i.wCageCodeIn }).Distinct();
                    __responseXml =
                        new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                    new XElement("Count", _result.Count),
                                    from p in _resultCage
                                    select new XElement("Data",
                                            new XElement("compNo", p.wCompNo),
                                            new XElement("cageCodeIn", p.wCageCodeIn),
                                            new XElement("rolling", _result.Where(q => q.wCageCodeIn == p.wCageCodeIn).Sum(q => q.wRolling) ?? 0),
                                            from r in _result.Where(q => q.wCageCodeIn == p.wCageCodeIn)
                                            select new XElement("Data",
                                                new XElement("currency", r.wCurrCode),
                                                new XElement("rolling", r.wRolling)
                                            )
                                   ),
                                   new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName));
                }
                //}
            } catch (Exception ex) {
                __errCode = 2;
                __errMsg = ex.Message;
            }
        }

        //cageRollingDtl
        /// <summary>
        /// cageRollingDtl
        /// </summary>
        private void GetCageRollingDtl() {
            try {
                //if (!string.IsNullOrEmpty(__yearMth) && __yearMth.Trim().Length != 6) {
                //    __errCode = 2;
                //    __errMsg = "Invalid parameter(s) provided,yearMth=" + __yearMth ?? string.Empty;
                //}
                //else {

                List<GetVLineCageRollingDtlResult> _result = _webApiInfo.GetVLineCageRollingDtl(
                        new GetVLineCageRollingDtlRt() {
                            pCompNo = __compNo,
                            pYearMonth = __yearMth,
                            bPageSize = __pageSize,
                            bPageNum = __pageNo
                        }, ref __errMsg);
                if (__errCode == 0) {
                    __responseXml =
                        new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("agentCode", p.wAgentCode),
                                            new XElement("inDatetime", p.wInDatetime),
                                            new XElement("outDatetime", p.wOutDatetime),
                                            new XElement("compNo", p.wCompNo),
                                            new XElement("currency", p.wCurrCode),
                                            new XElement("rolling", p.wRolling),
                                            new XElement("winloss", p.wWinLoss),
                                            new XElement("tranNo", p.wTranNo),
                                            new XElement("capital", p.wCapitalAmt),
                                            new XElement("markerRefno", p.wMarkerRefno),
                                            new XElement("remark", p.wRemark),
                                            new XElement("RecordCount", p.wRecordCount)
                                            ),
                                   new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName));
                }

                //}
            } catch (Exception ex) {
                __errCode = 2;
                __errMsg = ex.Message;
            }
        }

        //rollingTranDtl
        /// <summary>
        /// rollingTranDtl
        /// </summary>
        private void GetRollingTranDtl() {
            try {
                DateTime? _fromDate;
                DateTime? _toDate;
                if (__fDate == DateTime.MinValue) _fromDate = null; else _fromDate = __fDate;
                if (__tDate == DateTime.MinValue) _toDate = null; else _toDate = __tDate;

                string _tranNo = string.Empty;
                if (__valCollect["tranNo"] is string) _tranNo = __valCollect["tranNo"].ToString();
                if (string.IsNullOrEmpty(_tranNo) && _fromDate == null && _toDate == null) {
                    __errCode = 2;
                    __errMsg = "Invalid parameter(s) provided, tranNo=" + (_tranNo ?? string.Empty) + ", date=" + _fromDate + " - " + _toDate;
                } else {
                    List<GetVLineRollingTranDtlResult> _result = _webApiInfo.GetVLineRollingTranDtl(
                        new GetVLineRollingTranDtlRt() {
                            pTranNo = _tranNo,
                            pFromDate = _fromDate,
                            pToDate = _toDate,
                            bPageSize = __pageSize,
                            bPageNum = __pageNo
                        }, ref __errMsg);
                    if (__errCode == 0) {
                        __responseXml =
                            new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("agentCode", p.wAgentCode),
                                                new XElement("currency", p.wCurrCode),
                                                new XElement("rolling", p.wRolling),
                                                new XElement("compNo", p.wCompNo),
                                                new XElement("rollingDatetime", p.wRollDateTime),
                                                new XElement("tranNo", p.wTranNo),
                                                new XElement("shift", p.wShift),
                                                new XElement("remark", p.wRemark),
                                                new XElement("iouRefNo", p.wIOURefNo),
                                                new XElement("RecordCount", p.wRecordCount)
                                                ),
                                   new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName));
                    }

                }
            } catch (Exception ex) {
                __errCode = 2;
                __errMsg = ex.Message;
            }
        }

        //winlossLst
        /// <summary>
        /// winlossLst
        /// </summary>
        private void GetWinlossLst() {
            try {
                string _tranNo = string.Empty;
                if (__valCollect["tranNo"] is string) _tranNo = __valCollect["tranNo"].ToString();

                //if (__compNo < 0) {
                //    __errCode = 2;
                //    __errMsg = "Invalid parameter(s) provided, compNo=" + __compNo;
                //}
                //else {
                List<GetVLineWinlossLstResult> _result = _webApiInfo.GetVLineWinlossLst(
                        new GetVLineWinlossLstRt() {
                            pAgentCode = __agentCode,
                            pCompNo = __compNo,
                            pTranNo = _tranNo,
                            pYearMonth = __yearMth,
                            bPageSize = __pageSize,
                            bPageNum = __pageNo
                        }, ref __errMsg);
                if (__errCode == 0) {
                    __responseXml =
                        new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("acsid", p.RowID),
                                            new XElement("compNo", p.wCompNo),
                                            new XElement("agentCode", p.wAgentCode),
                                            new XElement("customer", p.wCustName),
                                            new XElement("currency", p.wCurrCode),
                                            new XElement("winloss", p.wWinLoss),
                                            new XElement("exitRemark", p.wLeaveRemark),
                                            new XElement("capitalRemark", p.wCapitalRemark),
                                            new XElement("inDatetime", p.wStartTime),
                                            new XElement("outDateTime", p.wEndTime),
                                            new XElement("rollTranNo", p.wRollTranNo),
                                            new XElement("RecordCount", p.wRecordCount)
                                            ),
                                   new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName));
                }

                //}
            } catch (Exception ex) {
                __errCode = 2;
                __errMsg = ex.Message;
            }
        }

        //expenseLst
        /// <summary>
        /// expenseLst
        /// </summary>
        private void GetExpenseLst() {
            try {
                //if (!string.IsNullOrEmpty(__yearMth) && __yearMth.Trim().Length != 6) {
                //    __errCode = 2;
                //    __errMsg = "Invalid parameter(s) provided, yearMth=" + __yearMth ?? string.Empty;
                //}
                //else {
                DateTime? _fromDate;
                DateTime? _toDate;
                if (__fDate == DateTime.MinValue) _fromDate = null; else _fromDate = __fDate;
                if (__tDate == DateTime.MinValue) _toDate = null; else _toDate = __tDate;

                List<GetVLineExpenseLstResult> _result = _webApiInfo.GetVLineExpenseLst(
                        new GetVLineExpenseLstRt() {
                            pYearMonth = __yearMth,
                            pFromDate = __fDate,
                            pToDate = __tDate,
                            bPageSize = __pageSize,
                            bPageNum = __pageNo
                        }, ref __errMsg);
                if (__errCode == 0) {
                    __responseXml =
                        new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("acsid", p.RowID),
                                            new XElement("compNo", p.wCompNo),
                                            new XElement("expenseType", p.wExpType),
                                            new XElement("currency", p.wCurrCode),
                                            new XElement("amount", p.wAmount),
                                            new XElement("customer", p.wCustName),
                                            new XElement("expDatetime", p.wDate),
                                            new XElement("RecordCount", p.wRecordCount)
                                            ),
                                   new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName));
                }

                //}
            } catch (Exception ex) {
                __errCode = 2;
                __errMsg = ex.Message;
            }
        }

        //chipDepositSummary
        /// <summary>
        /// chipDepositSummary
        /// </summary>
        private void GetChipDepositSummary() {
            try {
                List<GetVLineChipDepositSummaryResult> _result = _webApiInfo.GetVLineChipDepositSummary(
                        new GetVLineChipDepositSummaryRt() {
                            bPageSize = __pageSize,
                            bPageNum = __pageNo
                        }, ref __errMsg);
                if (__errCode == 0) {
                    var _resultAgent = _result.Select(i => new { i.wAgentCode, i.wCompNo, i.wRecordCount }).Distinct();

                    __responseXml =
                        new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                    new XElement("Count", _result.Count),
                                    from p in _resultAgent
                                    select new XElement("Data",
                                            new XElement("agentCode", p.wAgentCode),
                                            new XElement("compNo", p.wCompNo),
                                            new XElement("chipBBalance", _result.Where(q => q.wAgentCode == p.wAgentCode && q.wCompNo == p.wCompNo).Sum(q => q.wChipBBalanceHKD)),
                                            new XElement("chipIBalance", _result.Where(q => q.wAgentCode == p.wAgentCode && q.wCompNo == p.wCompNo).Sum(q => q.wChipIBalanceHKD)),
                                            from r in _result.Where(q => q.wAgentCode == p.wAgentCode && q.wCompNo == p.wCompNo)
                                            select new XElement("currencyData",
                                                new XElement("currency", r.wCurrCode),
                                                new XElement("chipBBalance", r.wChipBBalance),
                                                new XElement("chipIBalance", r.wChipIBalance)
                                            ),
                                            new XElement("RecordCount", p.wRecordCount)
                                       ),
                                   new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName));
                }
            } catch (Exception ex) {
                __errCode = 2;
                __errMsg = ex.Message;
            }
        }

        //chipDepositDetail
        /// <summary>
        /// chipDepositDetail
        /// </summary>
        private void GetChipDepositDetail() {
            try {
                //if (!string.IsNullOrEmpty(__yearMth) && __yearMth.Trim().Length != 6) {
                //    __errCode = 2;
                //    __errMsg = "Invalid parameter(s) provided, yearMth=" + __yearMth ?? string.Empty;
                //}
                //else {
                DateTime? _fromDate;
                DateTime? _toDate;
                if (__fDate == DateTime.MinValue) _fromDate = null; else _fromDate = __fDate;
                if (__tDate == DateTime.MinValue) _toDate = null; else _toDate = __tDate;

                List<GetVLineChipDepositDetailResult> _result = _webApiInfo.GetVLineChipDepositDetail(
                        new GetVLineChipDepositDetailRt() {
                            pAgentCode = __agentCode,
                            pCompNo = __compNo,
                            pYearMonth = __yearMth,
                            pFromDate = __fDate,
                            pToDate = __tDate,
                            bPageSize = __pageSize,
                            bPageNum = __pageNo
                        }, ref __errMsg);
                if (__errCode == 0) {
                    __responseXml =
                        new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("acsid", p.RowID),
                                            new XElement("agentCode", p.wAgentCode),
                                            new XElement("compNo", p.wCompNo),
                                            new XElement("currency", p.wCurrCode),
                                            new XElement("amount", p.wAmount),
                                            new XElement("remark", p.wRemark),
                                            new XElement("dt", p.wDate),
                                            new XElement("cageBalance", p.wCageBalance),
                                            new XElement("status", p.wStatus),
                                            new XElement("type", p.wType),
                                            new XElement("refNo", p.wRefNo),
                                            new XElement("RecordCount", p.wRecordCount)
                                            ),
                                   new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName));
                }

                //}
            } catch (Exception ex) {
                __errCode = 2;
                __errMsg = ex.Message;
            }
        }

        //syncLog
        /// <summary>
        /// syncLog
        /// </summary>
        private void GetSyncLog() {
            try {
                string _failOnly = GetValCollectString("failOnly");
                string _status = GetValCollectString("status");
                DateTime? _fromDt = GetValCollectDateTime("fromDt");
                DateTime? _toDt = GetValCollectDateTime("toDt");
                if (__pageSize < 0 || __pageSize > 500) {
                    throw new Exception("Range of Page Size should be from 1 to 500.(the default value is 100)");
                } else if (__pageSize == 0) {
                    __pageSize = 100;
                }

                if (_status != string.Empty && _status != "C" && _status != "O") {
                    throw new Exception("Invalid status.");
                }

                List<GetVLineSyncLogResult> _result = _webApiInfo.GetVLineSyncLog(
                        new GetVLineSyncLogRt() {
                            pFailOnly = _failOnly,
                            bPageSize = __pageSize,
                            bPageNum = __pageNo,
                            pStatus = _status,
                            pFromDate = _fromDt,
                            pToDate = _toDt
                        }, ref __errMsg);
                if (__errCode == 0) {
                    __responseXml =
                        new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("acsid", p.RowID),
                                            new XElement("apiName", p.wApiName),
                                            new XElement("url", p.wQueryStr),
                                            new XElement("postData", p.wPostData),
                                            new XElement("failCnt", p.wFailCnt),
                                            new XElement("dt", p.wCurDateTime),
                                            new XElement("status", p.wStatus),
                                            new XElement("lastTryDt", p.wUpdDt),
                                            new XElement("RecordCount", p.wRecordCount)
                                            ),
                                   new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName));
                }
            } catch (Exception ex) {
                __errCode = 2;
                __errMsg = ex.Message;
            }
        }

        //syncLogUpdate
        /// <summary>
        /// syncLogUpdate
        /// </summary>
        private void GetSyncLogUpdate() {
            try {
                string _failOnly = GetValCollectString("failOnly");
                //Use new SP
                //string[] statusArray = {"O", "C"};
                if (string.IsNullOrEmpty(__acsid) && (__result < 0 || __result > 1)) {
                    throw new Exception("acsid is null or status is null ");
                } else {
                    string pStatus = __result == 1 ? "O" : "C";

                    List<GetVLineSyncLogUpdateResult> _result = _webApiInfo.GetVLineSyncLogUpdate(
                        new GetVLineSyncLogUpdateRt() {
                            pRowIDs = __acsid,
                            pStatus = pStatus
                        }, ref __errMsg);

                    if (__errCode == 0) {
                        __responseXml =
                            new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("acsid", p.RowID),
                                                new XElement("status", p.wStatus)
                                                ),
                                   new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName)
                                                );
                    }
                }
            } catch (Exception ex) {
                __errCode = 2;
                __errMsg = ex.Message;
            }
        }

        //masterCodeLookup
        /// <summary>
        /// masterCodeLookup
        /// </summary>
        private void GetMasterCodeLookup() {
            try {
                string _type = GetValCollectString("type");

                if (string.IsNullOrEmpty(_type)) {
                    __errCode = 2;
                    __errMsg = "Invalid parameter(s) provided, type=" + _type ?? string.Empty;
                } else {
                    List<GetVLineMasterCodeLookupResult> _result = _webApiInfo.GetVLineMasterCodeLookup(
                        new GetVLineMasterCodeLookupRt() {
                            pType = _type
                        }, ref __errMsg);
                    if (__errCode == 0) {
                        __responseXml =
                            new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("Data",
                                                new XElement("code", p.wCode),
                                                new XElement("name", p.wName),
                                                new XElement("status", p.wStatus)
                                                ),
                                   new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName));
                    }

                }
            } catch (Exception ex) {
                __errCode = 2;
                __errMsg = ex.Message;
            }
        }

        //importAgent
        /// <summary>
        /// importAgent
        /// </summary>
        private void importAgent() {
            try {
                long _acsid = GetValCollectLong("acsid");
                string _upAgentCode = GetValCollectString("upAgentCode");
                string _cName = GetValCollectString("cName");
                string _eName = GetValCollectString("eName");
                string _sex = GetValCollectString("sex");
                string _tel = GetValCollectString("tel");
                string _smsChip = GetValCollectString("smsChip");
                string _smsIOU = GetValCollectString("smsIOU");
                string _smsRoll = GetValCollectString("smsRoll");
                string _passport = GetValCollectString("passport");
                string _nationality = GetValCollectString("nationality");
                string _smsLang = GetValCollectString("smsLang");
                DateTime? _createDate = GetValCollectDateTime("createDate");
                string _status = GetValCollectString("status");
                string _photoPassport = GetValCollectString("photoPassport");
                string _photoAuth = GetValCollectString("photoAuth");

                if (string.IsNullOrEmpty(__agentCode)) {
                    __errCode = 2;
                    __errMsg = "Invalid parameter(s) provided, agentCode=" + __agentCode ?? string.Empty;
                } else {
                    RollsMary.Web.Models.ApiAgent _agent = new RollsMary.Web.Models.ApiAgent {
                        RowID = _acsid,
                        wAgentCode = "V" + __agentCode,
                        wGroupNo = "V",
                        wAgentNo = __agentCode,
                        wLineGrp = "V",
                        wType = "AGENT",
                        wCName = _cName,
                        wEName = _eName,
                        wSex = _sex,
                        wTel = _tel,
                        wTelSMS = _smsChip,
                        wTelSMS_IOU = _smsIOU,
                        wTelSMS_Roll = _smsRoll,
                        wIDNo = _passport,
                        wNationality = _nationality,
                        wLang1 = _smsLang,
                        wCreateDate = _createDate ?? DateTime.Now,
                        wStatus = _status,
                        wPassport = _photoPassport,
                        wPhoto = _photoAuth
                    };
                    SyncApi _api = new SyncApi();
                    ApiVLineReturnData _result = _api.Process_ApiAgentFromVLine(_agent, "V" + _upAgentCode ?? string.Empty);
                    if (__errCode == 0) {
                        __responseXml =
                            new XElement("result",
                                        new XElement("Code", _result.Code),
                                        new XElement("Msg", _result.Msg),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                        new XElement("Count", 1),
                                         new XElement("Data",
                                                new XElement("acsid", _result.acsid),
                                                new XElement("acsAgentCode", _result.acsAuthCode)
                                                ),
                                   new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName));
                    }
                }

            } catch (Exception ex) {
                __errCode = 2;
                __errMsg = ex.Message;
            }
        }

        private void importAuth() {
            try {
                long _acsid = GetValCollectLong("acsid");
                string _agentCode = GetValCollectString("agentCode");
                string _cName = GetValCollectString("cName");
                string _eName = GetValCollectString("eName");
                string _sex = GetValCollectString("sex");
                string _tel = GetValCollectString("tel");
                string _passport = GetValCollectString("passport");
                //string _smsChip = GetValCollectString("smsChip");
                //string _smsIOU = GetValCollectString("smsIOU");
                //string _smsRoll = GetValCollectString("smsRoll");
                string _nationality = GetValCollectString("nationality");
                //string _smsLang = GetValCollectString("smsLang");
                DateTime? _createDate = GetValCollectDateTime("createDate");
                string _status = GetValCollectString("status");
                string _photoPassport = GetValCollectString("photoPassport");
                string _photoAuth = GetValCollectString("photoAuth");
                string _allowChip = GetValCollectString("allowChip");
                string _allowExp = GetValCollectString("allowExp");
                string _allowIOU = GetValCollectString("allowIOU");
                string _allowComm = GetValCollectString("allowComm");
                string _allowRoom = GetValCollectString("allowRoom");

                if (string.IsNullOrEmpty(_agentCode)) {
                    __errCode = 2;
                    __errMsg = "Invalid parameter(s) provided, agentCode=" + __agentCode ?? string.Empty;
                } else {
                    RollsMary.Web.Models.ApiAgent _agent = new RollsMary.Web.Models.ApiAgent {
                        RowID = _acsid,
                        wAgentCode = "V" + _agentCode,
                        wLineGrp = "V",
                        wGroupNo = "V",
                        wAgentNo = _agentCode,
                        wType = "AUTH",
                        wCName = _cName,
                        wEName = _eName,
                        wSex = _sex,
                        wTel = _tel,
                        //wTelSMS = _smsChip,
                        //wTelSMS_IOU = _smsIOU,
                        //wTelSMS_Roll = _smsRoll,
                        wIDNo = _passport,
                        wNationality = _nationality,
                        //wLang1 = _smsLang,
                        wCreateDate = _createDate ?? DateTime.Now,
                        wStatus = _status,
                        wPassport = _photoPassport,
                        wPhoto = _photoAuth,
                        wAuStore = _allowChip,
                        wAuExp = _allowExp,
                        wAuIOU = _allowIOU,
                        wAuComm = _allowComm,
                        wAuRoom = _allowRoom
                    };
                    SyncApi _api = new SyncApi();
                    ApiVLineReturnData _result = _api.Process_ApiAgentFromVLine(_agent, "V" + _agentCode ?? string.Empty);
                    if (__errCode == 0) {
                        __responseXml =
                            new XElement("result",
                                        new XElement("Code", _result.Code),
                                        new XElement("Msg", _result.Msg),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                        new XElement("Count", 1),
                                         new XElement("Data",
                                                new XElement("acsid", _result.acsid),
                                                new XElement("acsAuthCode", _result.acsAuthCode)
                                                ),
                                   new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName));
                    }
                }

            } catch (Exception ex) {
                __errCode = 2;
                __errMsg = ex.Message;
            }

        }

        private string GetValCollectString(string pKey) {
            string _value = string.Empty;
            try {
                if (__valCollect[pKey] is string) _value = __valCollect[pKey].ToString();
            } catch (Exception ex) {
            }
            return _value;
        }

        private int GetValCollectInt(string pKey) {
            int _value = 0;
            try {
                if (__valCollect[pKey] is string) int.TryParse(__valCollect[pKey].ToString(), out _value);
            } catch (Exception ex) {
            }
            return _value;

        }
        private long GetValCollectLong(string pKey) {
            long _value = 0;
            try {
                if (__valCollect[pKey] is string) long.TryParse(__valCollect[pKey].ToString(), out _value);
            } catch (Exception ex) {
            }
            return _value;
        }

        /// <summary>
        /// 修改為找不到Key，則返回NULL
        /// </summary>
        /// <param name="pKey"></param>
        /// <returns></returns>
        private DateTime? GetValCollectDateTime(string pKey) {
            // Jay: No try catch here, otherwise, caller dun know whats wrong with the call
            if (__valCollect[pKey] is string) {
                DateTime _value = DateTime.Now;
                _value = DateTime.Parse(__valCollect[pKey].ToString());
                return _value;
            }
            return null;
        }


        private void GetFoodDrinkBal() {
            if ((string.IsNullOrEmpty(__agentCodeIn) && __compNo == 0)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetFoodDrinkBalByDrinkGrpResult> results = _webApiInfo.GetFoodDrinkBalByDrinkGrp(
                        new GetFoodDrinkBalByDrinkGrpRt() {
                            pAgentCodeIn = __agentCodeIn,
                            pCompNo = __compNo,
                            pYearMth = "",
                            pLocationGrp = ""
                        }, ref __errMsg);
                if (__errCode == 0) {

                    //foreach (spqGetFoodDrinkBalByDrinkGrpResult result in results) {
                    if (results.Count == 2)
                        __responseXml = new XElement("results",

                            //new XElement("DrinkGrp0", results[0].RowID),
                            new XElement("CurrFDshareAmt",
                                (results[0].wBFDrinkAmount.HasValue ? results[0].wBFDrinkAmount.Value : 0)
                                - (results[0].wExpAmount.HasValue ? results[0].wExpAmount.Value : 0)
                                - (results[0].wCardExpAmountInt.HasValue ? results[0].wCardExpAmountInt.Value : 0)
                                - (results[0].wCardExpAmountExt.HasValue ? results[0].wCardExpAmountExt.Value : 0)),
                             new XElement("NextFDshareAmt",
                                  (results[0].wBFDrinkAmount.HasValue ? results[0].wBFDrinkAmount.Value : 0)
                                + (results[0].wDrinkShareAmount.HasValue ? results[0].wDrinkShareAmount.Value : 0)
                                - (results[0].wExpAmount.HasValue ? results[0].wExpAmount.Value : 0)
                                - (results[0].wCardExpAmountInt.HasValue ? results[0].wCardExpAmountInt.Value : 0)
                                - (results[0].wCardExpAmountExt.HasValue ? results[0].wCardExpAmountExt.Value : 0)),
                             new XElement("BFDrinkShareAmt", results[0].wBFDrinkAmount),
                             new XElement("DrinkShareAmt", results[0].wDrinkShareAmount),
                             new XElement("ExpShareAmt", results[0].wExpAmount),
                             new XElement("CardExpIntAmt", results[0].wCardExpAmountInt),
                             new XElement("CardExpIntExt", results[0].wCardExpAmountExt),
                            //new XElement("DrinkGrp1", results[1].RowID),
                            new XElement("CurrFDnonshareAmt",
                                (results[1].wBFDrinkAmount.HasValue ? results[1].wBFDrinkAmount.Value : 0)
                                - (results[1].wExpAmount.HasValue ? results[1].wExpAmount.Value : 0)
                                - (results[1].wCardExpAmountInt.HasValue ? results[1].wCardExpAmountInt.Value : 0)
                                - (results[1].wCardExpAmountExt.HasValue ? results[1].wCardExpAmountExt.Value : 0)),
                             new XElement("NextFDnonshareAmt",
                                  (results[1].wBFDrinkAmount.HasValue ? results[1].wBFDrinkAmount.Value : 0)
                                + (results[1].wDrinkShareAmount.HasValue ? results[1].wDrinkShareAmount.Value : 0)
                                - (results[1].wExpAmount.HasValue ? results[1].wExpAmount.Value : 0)
                                - (results[1].wCardExpAmountInt.HasValue ? results[1].wCardExpAmountInt.Value : 0)
                                - (results[1].wCardExpAmountExt.HasValue ? results[1].wCardExpAmountExt.Value : 0)),
                             new XElement("BFDrinknonShareAmt", results[1].wBFDrinkAmount),
                             new XElement("DrinknonShareAmt", results[1].wDrinkShareAmount),
                             new XElement("ExpnonShareAmt", results[1].wExpAmount),
                             new XElement("CardExpIntnonShareAmt", results[1].wCardExpAmountInt),
                             new XElement("CardExpIntnonShareExt", results[1].wCardExpAmountExt),
                             new XElement("CommAmt", results.Sum(p => p.wCommAmount) ?? 0),
                             new XElement("BFExpAmt", results.Sum(p => p.wBFExpAmount) ?? 0),
                             new XElement("SubBFExpAmt", results.Sum(p => p.wCommAmount) - results.Sum(p => p.wBFExpAmount)));


                }
            }
        }

        //agentCodeIn
        /// <summary>
        /// agentCodeIn
        /// </summary>
        private void GetAgentCodeIn() {
            try {
                List<GetAgentByCodeNullableResult> _result = _webApiInfo.GetAgentByCodeNullable(
                        new GetAgentByCodeNullableRt() {
                            pAgentCode = __agentCode,
                            pLineGrp = "V"
                        }, ref __errMsg);
                if (__errCode == 0) {
                    __responseXml =
                        new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("agentCode", p.wAgentCode),
                                            new XElement("agentCodeIn", p.wAgentCodeIn)
                                            ),
                                   new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName));
                }


            } catch (Exception ex) {
                __errCode = 2;
                __errMsg = ex.Message;
            }
        }
        //resync
        /// <summary>
        /// resync
        /// </summary>
        private void ReSyncTran() {
            try {

                DateTime? _fromDt = GetValCollectDateTime("fromDt");
                DateTime? _toDt = GetValCollectDateTime("toDt");
                string _ACSId = GetValCollectString("ascid");
                string _transType = GetValCollectString("transType");
                if (string.IsNullOrEmpty(_transType)) {
                    _transType = "ALL";
                }

                //Validation
                if (_fromDt == null || _toDt == null) {
                    __errCode = 3;
                    __errMsg = "Must have from datetime and to datetime";
                } else if ((_toDt ?? DateTime.MaxValue).Subtract(_fromDt ?? DateTime.MinValue).TotalDays > 1) {
                    __errCode = 4;
                    __errMsg = "Date range cannot larger than 1 day, please use this api for very specific time range.";
                } else {
                    // Run and return
                    int _result = _webApiInfo.ReSyncTran(new ReSyncTranRt() {
                        pFromDt = _fromDt,
                        pToDt = _toDt,
                        pASCId = _ACSId,
                        pTransType = _transType
                    }, ref __errCode, ref __errMsg);

                    if (__errCode == 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                        new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName),
                                        new XElement("RecordCount", _result)
                                        );
                    }
                }
            } catch (Exception ex) {
                __errCode = 2;
                __errMsg = ex.Message;
            }
        }


        /// Auth Agent Loan        
        private void GetAgentLoan() {
            try {
                DateTime? _fromDate;
                DateTime? _toDate;
                if (__startTime == DateTime.MinValue) _fromDate = null; else _fromDate = __startTime;
                if (__endTime == DateTime.MinValue) _toDate = null; else _toDate = __endTime;

                if (string.IsNullOrEmpty(__agentCode) && string.IsNullOrEmpty(__agentCodeIn) && string.IsNullOrEmpty(__agentName)) {
                    __errCode = 3;
                    __errMsg = "Invalid parameter(s) provided, Agent Information";
                } else {
                    List<GetVLineAgentLoanResult> _result = _webApiInfo.GetVLineAgentLoan(
                        new GetVLineAgentLoanRt() {
                            pAgentCodeIn = __agentCodeIn,
                            pAgentCode = __agentCode,
                            pAgentName = __agentName,
                            pFromDate = _fromDate,
                            pToDate = _toDate,
                            pYearMonth = __yearMth.Replace("-", ""),
                            pCompNo = __hallId
                        }, ref __errMsg);
                    if (__errCode == 0) {
                        __responseXml =
                            new XElement("loan",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("loanRecord",
                                                new XElement("loanID", p.RowID),
                                                new XElement("loanSeqNumber", p.wRefNo),
                                                new XElement("agentCodeIn", p.wAgentCodeIn),
                                                new XElement("agentCode", p.wAgentCode),
                                                new XElement("agentCode_Old", p.wAgentCode_Old),
                                                new XElement("agentName", p.wAgentName),
                                                new XElement("borrower", p.wBorrower),
                                                new XElement("loandAmount", p.wLoanAmount),
                                                new XElement("pendingAmount", p.wPendingAmount),
                                                new XElement("hallID", p.wCompNo),
                                                new XElement("hallName", p.wCompName),
                                                new XElement("createdDateTime", p.wCurDateTime.ToString(ConstantString.STR_DATETIME_LONG)),
                                                new XElement("interestFreeDay", p.wCreditDay),
                                                new XElement("loanType", p.wIOUType),
                                                new XElement("handlerName", p.wUserName),
                                                new XElement("remark", p.wRemark),
                                                new XElement("operationType", p.wOperationType),
                                                new XElement("daysPassed", p.wDaysPassed),
                                                new XElement("shiftDate", p.wDate.ToString(ConstantString.STR_DATE)),
                                                new XElement("shiftNum", p.wShift),
                                                new XElement("refLoanID", p.wVoidRid > 0 ? p.wVoidRid.ToString() : "")
                                                ),
                                       new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName));
                    }
                }
            } catch (Exception ex) {
                __errCode = 2;
                __errMsg = ex.Message;
            }
        }

        /// Auth Agent Rolling        
        private void GetAgentRolling() {
            try {
                DateTime? _fromDate;
                DateTime? _toDate;
                if (__startTime == DateTime.MinValue) _fromDate = null; else _fromDate = __startTime;
                if (__endTime == DateTime.MinValue) _toDate = null; else _toDate = __endTime;

                if (string.IsNullOrEmpty(__agentCode) && string.IsNullOrEmpty(__agentCodeIn) && string.IsNullOrEmpty(__agentName)) {
                    __errCode = 3;
                    __errMsg = "Invalid parameter(s) provided, Agent Information";
                } else {
                    List<GetVLineAgentRollingResult> _result = _webApiInfo.GetVLineAgentRolling(
                        new GetVLineAgentRollingRt() {
                            pAgentCodeIn = __agentCodeIn,
                            pAgentCode = __agentCode,
                            pAgentName = __agentName,
                            pFromDate = _fromDate,
                            pToDate = _toDate,
                            pYearMonth = __yearMth.Replace("-", ""),
                            pCompNo = __hallId
                        }, ref __errMsg);
                    if (__errCode == 0) {
                        __responseXml =
                            new XElement("rolling",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("rollingRecord",
                                                new XElement("rollingID", p.RowID),
                                                new XElement("rollingSeqNumber", p.wSeqNo),
                                                new XElement("loanSeqNumber", p.wIOURefNo),
                                                new XElement("isAdd", p.wIsAdd),
                                                new XElement("agentCodeIn", p.wAgentCodeIn),
                                                new XElement("agentCode", p.wAgentCode),
                                                new XElement("agentCode_Old", p.wAgentCode_Old),
                                                new XElement("agentName", p.wAgentName),
                                                new XElement("rollingAmount", p.wRolling),
                                                new XElement("hallID", p.wCompNo),
                                                new XElement("hallName", p.wCageName),
                                                new XElement("createdDateTime", p.wRollDateTime.ToString(ConstantString.STR_DATETIME_LONG)),
                                                new XElement("roundSeqNumber", p.wTranNo),
                                                new XElement("shiftNum", p.wShift),
                                                new XElement("remark", p.wRemark),
                                                new XElement("operationType", p.wOperationType),
                                                new XElement("status", "2"),
                                                new XElement("shiftDate", p.wDate == null ? "" : p.wDate.Value.ToString(ConstantString.STR_DATE)),
                                                new XElement("isBChip", p.wIsBChip)
                                                ),
                                       new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName));
                    }
                }
            } catch (Exception ex) {
                __errCode = 2;
                __errMsg = ex.Message;
            }
        }

        /// Auth Agent Consumption
        private void GetAgentConsumption() {
            try {
                DateTime? _fromDate;
                DateTime? _toDate;
                if (__startTime == DateTime.MinValue) _fromDate = null; else _fromDate = __startTime;
                if (__endTime == DateTime.MinValue) _toDate = null; else _toDate = __endTime;

                if (string.IsNullOrEmpty(__agentCode) && string.IsNullOrEmpty(__agentCodeIn) && string.IsNullOrEmpty(__agentName)) {
                    __errCode = 3;
                    __errMsg = "Invalid parameter(s) provided, Agent Information";
                } else {
                    List<GetVLineAgentExpenseResult> _result = _webApiInfo.GetVLineAgentExpense(
                        new GetVLineAgentExpenseRt() {
                            pAgentCodeIn = __agentCodeIn,
                            pAgentCode = __agentCode,
                            pAgentName = __agentName,
                            pFromDate = _fromDate,
                            pToDate = _toDate,
                            pYearMonth = __yearMth.Replace("-", ""),
                            pCompNo = __hallId,
                            pExpTypeCode = __consumptionType
                        }, ref __errMsg);
                    if (__errCode == 0) {
                        __responseXml =
                            new XElement("consumption",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("consumptionRecord",
                                                new XElement("voucherID", p.RowID),
                                                new XElement("agentCodeIn", p.wAgentCodeIn),
                                                new XElement("agentCode", p.wAgentCode),
                                                new XElement("agentCode_Old", p.wAgentCode_Old),
                                                new XElement("agentName", p.wAgentName),
                                                new XElement("voucherSeqNumber", p.wVoucherNo),
                                                new XElement("hallID", p.wCompNo),
                                                new XElement("hallName", p.wCompName),
                                                new XElement("consumptionType", p.wExpTypeCode),
                                                new XElement("consumedAmount", p.wAmount),
                                                new XElement("consumer", p.wCustName),
                                                new XElement("createdDateTime", p.wCurDateTime == null ? "" : p.wCurDateTime.Value.ToString(ConstantString.STR_DATETIME_LONG)),
                                                new XElement("remark", p.wRemark),
                                                new XElement("status", "2"),
                                                new XElement("shiftDate", p.wDate == null ? "" : p.wDate.Value.ToString(ConstantString.STR_DATE)),
                                                new XElement("shiftNum", p.wShift)
                                                ),
                                       new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName));
                    }
                }
            } catch (Exception ex) {
                __errCode = 2;
                __errMsg = ex.Message;
            }
        }



        /// Auth Agent Deposit Card
        private void GetAgentDepositCard() {
            try {
                DateTime? _fromDate;
                DateTime? _toDate;
                if (__startTime == DateTime.MinValue) _fromDate = null; else _fromDate = __startTime;
                if (__endTime == DateTime.MinValue) _toDate = null; else _toDate = __endTime;

                if (string.IsNullOrEmpty(__agentCode) && string.IsNullOrEmpty(__agentCodeIn) && string.IsNullOrEmpty(__agentName)) {
                    __errCode = 3;
                    __errMsg = "Invalid parameter(s) provided, Agent Information";
                } else {
                    List<GetVLineAgentDepositCardResult> _result = _webApiInfo.GetVLineAgentDepositCard(
                        new GetVLineAgentDepositCardRt() {
                            pAgentCodeIn = __agentCodeIn,
                            pAgentCode = __agentCode,
                            pAgentName = __agentName,
                            pFromDate = _fromDate,
                            pToDate = _toDate,
                            pYearMonth = __yearMth.Replace("-", ""),
                            pCompNo = __hallId
                        }, ref __errMsg);
                    if (__errCode == 0) {
                        __responseXml =
                            new XElement("depositCard",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("depositCardRecord",
                                                new XElement("cardSerialID", p.RowID),
                                                new XElement("agentCodeIn", p.wAgentCodeIn),
                                                new XElement("agentCode", p.wAgentCode),
                                                new XElement("agentCode_Old", p.wAgentCode_Old),
                                                new XElement("agentName", p.wAgentName),
                                                new XElement("cardAmount", p.wCashChip),
                                                new XElement("balanceAmount", p.wTotSetAmt_Cash),
                                                new XElement("shiftNum", p.wShift),
                                                new XElement("hallID", p.wCompNo),
                                                new XElement("hallName", p.wCompName),
                                                new XElement("createdDateTime", p.wCurDateTime.ToString(ConstantString.STR_DATETIME_LONG)),
                                                new XElement("handlerName", p.wUserName),
                                                new XElement("operationType", p.wOperationType),
                                                new XElement("shiftDate", p.wDate.ToString(ConstantString.STR_DATE)),
                                                new XElement("remark", p.wRemark),
                                                new XElement("status", "2")
                                                ),
                                       new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName));
                    }
                }
            } catch (Exception ex) {
                __errCode = 2;
                __errMsg = ex.Message;
            }
        }

        /// Auth Agent Deposit Receipt
        private void GetAgentDepositReceipt() {
            try {
                DateTime? _fromDate;
                DateTime? _toDate;
                if (__startTime == DateTime.MinValue) _fromDate = null; else _fromDate = __startTime;
                if (__endTime == DateTime.MinValue) _toDate = null; else _toDate = __endTime;

                if (string.IsNullOrEmpty(__agentCode) && string.IsNullOrEmpty(__agentCodeIn) && string.IsNullOrEmpty(__agentName)) {
                    __errCode = 3;
                    __errMsg = "Invalid parameter(s) provided, Agent Information";
                } else {
                    List<GetVLineAgentDepositReceiptResult> _result = _webApiInfo.GetVLineAgentDepositReceipt(
                        new GetVLineAgentDepositReceiptRt() {
                            pAgentCodeIn = __agentCodeIn,
                            pAgentCode = __agentCode,
                            pAgentName = __agentName,
                            pFromDate = _fromDate,
                            pToDate = _toDate,
                            pYearMonth = __yearMth.Replace("-", ""),
                            pCompNo = __hallId
                        }, ref __errMsg);
                    if (__errCode == 0) {
                        __responseXml =
                            new XElement("receipt",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("receiptRecord",
                                                new XElement("depositTicketID", p.RowID),
                                                new XElement("transactionType", p.wTransactionType),
                                                new XElement("depositTicketType", p.wTransactionType),
                                                new XElement("agentCodeIn", p.wAgentCodeIn),
                                                new XElement("agentCode", p.wAgentCode),
                                                new XElement("agentCode_Old", p.wAgentCode_Old),
                                                new XElement("agentName", p.wAgentName),
                                                new XElement("depositTicketAmount", p.wTransactionType == "CS" ? p.wCashChip : p.wSettleAmount),
                                                new XElement("rollexSeqno", p.wRefNo),
                                                new XElement("hallID", p.wCompNo),
                                                new XElement("hallName", p.wCompName),
                                                new XElement("createdDateTime", p.wCurDateTime.ToString(ConstantString.STR_DATETIME_LONG)),
                                                new XElement("shiftNum", p.wShift),
                                                new XElement("remark", p.wRemark),
                                                new XElement("shiftDate", p.wDate.ToString(ConstantString.STR_DATE))
                                                ),
                                       new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName));
                    }
                }
            } catch (Exception ex) {
                __errCode = 2;
                __errMsg = ex.Message;
            }
        }

        /// Auth Agent Deposit Receipt
        private void GetAgentScene() {
            try {
                DateTime? _fromDate;
                DateTime? _toDate;
                if (__startTime == DateTime.MinValue) _fromDate = null; else _fromDate = __startTime;
                if (__endTime == DateTime.MinValue) _toDate = null; else _toDate = __endTime;

                if (string.IsNullOrEmpty(__agentCode) && string.IsNullOrEmpty(__agentCodeIn) && string.IsNullOrEmpty(__agentName)) {
                    __errCode = 3;
                    __errMsg = "Invalid parameter(s) provided, Agent Information";
                } else {
                    List<GetVLineAgentSceneResult> _result = _webApiInfo.GetVLineAgentScene(
                        new GetVLineAgentSceneRt() {
                            pAgentCodeIn = __agentCodeIn,
                            pAgentCode = __agentCode,
                            pAgentName = __agentName,
                            pFromDate = _fromDate,
                            pToDate = _toDate,
                            pYearMonth = __yearMth.Replace("-", ""),
                            pCompNo = __hallId
                        }, ref __errMsg);
                    if (__errCode == 0) {
                        __responseXml =
                            new XElement("Scenes",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                        new XElement("Count", _result.Count),
                                        from p in _result
                                        select new XElement("scenesRecord",
                                                new XElement("scenesID", p.RowID),
                                                new XElement("agentCodeIn", p.wAgentCodeIn),
                                                new XElement("agentCode", p.wAgentCode),
                                                new XElement("agentCode_Old", p.wAgentCode_Old),
                                                new XElement("agentName", p.wAgentName),
                                                new XElement("stageNumber", p.wTableName),
                                                new XElement("enterAmount", p.wCapitalRemark),
                                                new XElement("leaveAmount", p.wLeaveRemark),
                                                new XElement("udNumber", p.wWinLoss),
                                                new XElement("rollingAmount", p.wRollingAmt),
                                                new XElement("hallID", p.wCompNo),
                                                new XElement("hallName", p.wCompName),
                                                new XElement("startDateTime", p.wStartTime == null ? "" : p.wStartTime.Value.ToString(ConstantString.STR_DATETIME_LONG)),
                                                new XElement("endDateTime", p.wEndTime == null ? "0000-00-00 00:00:00.000000" : p.wEndTime.Value.ToString(ConstantString.STR_DATETIME_LONG)),
                                                new XElement("roundSeqNumber", p.wRollTranNo),
                                                new XElement("shiftDate", p.wDate.ToString(ConstantString.STR_DATE)),
                                                new XElement("remark", p.wRemark),
                                                new XElement("status", "2")
                                                ),
                                       new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName));
                    }
                }
            } catch (Exception ex) {
                __errCode = 2;
                __errMsg = ex.Message;
            }
        }
    }
}
