using RollsMary.Data.Infos.WebApi;
//using RollsMary.Data.RequestModels.Base;
//using RollsMary.Data.RequestModels.Settlement;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Web.Helpers;
using RollsMary.Web.Models;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using System.Web.UI.WebControls;
using System.Xml.Linq;

namespace RollsMary.Web.Api_For_UO.AgentInfo {
    public partial class AgentSummary : System.Web.UI.Page {

        NameValueCollection __valCollect;

        XElement __responseXml = new XElement("Empty");
        WebApiInfo _webApiInfo = new WebApiInfo();
        //Data.Infos.Settlement.SettlementInfo _settleInfo = new Data.Infos.Settlement.SettlementInfo();
        //Data.Infos.Base.BaseInfo _baseInfo = new Data.Infos.Base.BaseInfo();
        ApiUtil _util = new ApiUtil();

        string __systemId = string.Empty;
        string __licenseKey = string.Empty;
        string __apiName = string.Empty;
        string __agentCode = string.Empty;
        string __cardNo = string.Empty;
        string __yearMth = string.Empty;
        int __compNo = 0;
        string __cageCodeIn = string.Empty;
        string __vipRoomId = string.Empty;
        decimal __amount;
        string __cardType = string.Empty;
        int __drinkGrp = 0;
        string __expType = string.Empty;

        int? __errCode = 0;
        string __errMsg = string.Empty;

        protected void Page_Load(object sender, EventArgs e) {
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

                if (__valCollect["systemId"] is string) __systemId = __valCollect["systemId"].ToString();
                if (__valCollect["licenseKey"] is string) __licenseKey = __valCollect["licenseKey"].ToString();
                if (__valCollect["apiName"] is string) __apiName = __valCollect["apiName"].ToString();
                if (__valCollect["agentCode"] is string) __agentCode = __valCollect["agentCode"].ToString();
                if (__valCollect["cardNo"] is string) __cardNo = __valCollect["cardNo"].ToString();
                if (__valCollect["yearMth"] is string) __yearMth = __valCollect["yearMth"].ToString();
                if (__valCollect["compNo"] is string) int.TryParse(__valCollect["compNo"].ToString(), out __compNo);
                if (__valCollect["cageCodeIn"] is string) __cageCodeIn = __valCollect["cageCodeIn"].ToString();
                if (__valCollect["roomId"] is string) __vipRoomId = __valCollect["roomId"].ToString();
                if (__valCollect["amount"] is string) decimal.TryParse(__valCollect["amount"].ToString(), out __amount);
                if (__valCollect["cardType"] is string) __cardType = __valCollect["cardType"].ToString();
                if (__valCollect["drinkGrp"] is string) int.TryParse(__valCollect["drinkGrp"].ToString(), out __drinkGrp);
                if (__valCollect["expType"] is string) __expType = __valCollect["expType"].ToString();

                //WriteApiLogRt _log = new WriteApiLogRt() {
                //    pSrc = "UOApps",
                //    pTranType = "I",
                //    pApiName = __apiName,
                //    pQueryStr = SysUtil.Decrpt_And_ConvertToString(Request.RawUrl, false),
                //    pPostData = _postData,
                //    pFailCnt = 0,
                //};

                if (SysUtil.IsApiLicense_Ok(__systemId, __licenseKey) || true) {
                    _util.HttpContextCurrentAppSet("gbFromUO", "Y");

                    if (string.IsNullOrEmpty(__agentCode) && !string.IsNullOrEmpty(__cardNo)) {
                        var _mAgent = _webApiInfo.GetAgentBySmartCard(new GetAgentBySmartCardRt() { pCardNo = __cardNo }, ref __errMsg);
                        if (_mAgent.Any()) {
                            __agentCode = _mAgent.FirstOrDefault().wAgentCode;
                        }
                    }

                    switch (__apiName) {
                        case "AgentSummary":
                            GetAgentSummary();
                            break;
                        case "BAmount":
                            GetBAmount();
                            break;
                        case "IAmount":
                            GetIAmount();
                            break;
                        case "IOUAmount":
                            GetIOUAmount();
                            break;
                        case "Rolling":
                            GetRolling();
                            break;
                        case "ExpAmount":
                            GetExpAmount();
                            break;
                        case "BFDrinkAmount":
                            GetBFDrinkAmount();
                            break;
                        case "CommDrinkAmount":
                            GetCommDrinkAmount();
                            break;
                        case "CardRight":
                            GetCardRight();
                            break;
                        case "AgentCardList":
                            GetAgentCardList();
                            break;
                        case "CageTable":
                            GetVwTable();
                            break;
                        case "CageVIPRoom":
                            GetVwTableHeader();
                            break;
                        case "CageVIPRoomDtl":
                            GetVwTableDetail();
                            break;
                        case "HaveEnoughPoints":
                            GetHaveEnoughPoints();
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
                /* Remark by Mark 2018-01-30
                _log.pResponse = __responseXml.ToString();
                //__wcfSync.InserteAPILog(_log);
                _log.pCompNo = 98;
                _webApiInfo.WriteApiLog(_log, ref __errCode, ref __errMsg);
                */
                //Log
                _logUtil.LogApi("API_UO", "AgentSummary", __apiName, __startCallDate, __valCollect, __responseXml);
                Response.Write(__responseXml.ToString());
            } catch (Exception ex) {
                string _responseStr = "[Err]" + ex.Message + "\r\n" + ex.StackTrace + "\r\n";
                Response.Write(string.Format("{0}\t{1}\r\n{2}\r\n\r\n", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME), "", _responseStr));
                _logUtil.LogApi("API_UO", "AgentSummary", __apiName, __startCallDate, __valCollect, string.Empty, ex);
            }
        }

        /// <summary>
        /// OP#33757  LIVE ISSUES API Return多了一個 
        /// </summary>
        private void GetAgentSummary() {
            string _msg = string.Empty;
            List<Data.DataContext.WebApiContext.GetMthEndCurrListResult> _currLst = new List<Data.DataContext.WebApiContext.GetMthEndCurrListResult>();
            List<Data.DataContext.WebApiContext.GetAgentPointExpByCompResult> _agentPointLst = new List<Data.DataContext.WebApiContext.GetAgentPointExpByCompResult>();

            if ((string.IsNullOrEmpty(__agentCode) && string.IsNullOrEmpty(__cardNo)) || __yearMth.Length != 6) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                if (string.IsNullOrEmpty(__agentCode) && !(string.IsNullOrEmpty(__cardNo))) {
                    //var _qCard = __wcf.GetMAgentCardByCardNo(__cardNo);
                    var _qCard = _webApiInfo.GetAgentCardByCardNo(new GetAgentCardByCardNoRt() { pCardNo = __cardNo }, ref _msg);
                    if (_qCard.Any()) {
                        //__agentCode = __wcf.GetMAgentByCodeIn(_qCard.FirstOrDefault().wAgentCodeIn).FirstOrDefault().wAgentCode;
                        __agentCode = _webApiInfo.GetAgentByCodeIn(_qCard.First().wAgentCodeIn).Select(q => q.wAgentCode).FirstOrDefault();
                    }
                }
                var _result = _webApiInfo.GetAgentSummary_AmountByCageByAgentCode(
                    new GetAgentSummary_AmountByCageByAgentCodeRt() { pAgentCode = __agentCode, pYearMth = __yearMth }, ref _msg);

                var _result_MthEndComm = _webApiInfo.GetMthEndComm(
                 new GetMthEndCommRt() { pCompNo = 10, pAgentCodeIn = "", pAgentCode = __agentCode, pYearMth = __yearMth, pLocationGrp = "mac01" }, ref _msg);

                //_currLst = _webApiInfo.GetCurrList_All("", "HKD", __yearMth, "", ref _msg);
                _currLst = _webApiInfo.GetMthEndCurrList(new GetMthEndCurrListRt { pYearMth = __yearMth }, ref _msg);

                GetAgentPointExpByCompRt _rt = new GetAgentPointExpByCompRt() {
                    pYearMth = __yearMth,
                    pAgentCodeIn = _result.Select(s => s.wAgentCodeIn).FirstOrDefault(),
                    pUpLvlAgentCodeIn = "",
                    pLineGrp = ""
                };
                _agentPointLst = _webApiInfo.GetAgentPointExpByComp(_rt, ref _msg);


                if (_agentPointLst != null) {
                    decimal _drinkShareAmount = 0;
                    decimal _drinkNonShareAmount = 0;
                    decimal _bfdrinkAmount = 0;
                    decimal _bfExpAmount = 0;
                    decimal _expAmount = 0;
                    decimal _fxRate = 0;
                    decimal _commission = 0;
                    decimal _rolling = 0;
                    //2019-09-19 18:22:21  OP#33757 Fix BFDrinkAmount重複問題, 將積分相關的Join CompNo, 加上CageCodeIn(wExpAmount,  wExpAmoutIOU, wBFExpAmount, wBFDrinkAmout)   ***s***
                    foreach (Data.DataContext.WebApiContext.GetAgentSummary_AmountByCageResult _rtn in _result.Where(s => s.wCompNo > 0).ToList()) {
                        _drinkShareAmount = 0;
                        _drinkNonShareAmount = 0;
                        _bfdrinkAmount = 0;
                        _bfExpAmount = 0;
                        _expAmount = 0;
                        _fxRate = 0;
                        // foreach (Data.DataContext.WebApiContext.GetAgentPointExpByCompResult _rec in _agentPointLst.Where(q => q.wCompNo == _rtn.wCompNo).ToList()) {
                        foreach (Data.DataContext.WebApiContext.GetAgentPointExpByCompResult _rec in _agentPointLst.Where(q => q.wCageCodeIn == _rtn.wCageCodeIn).ToList()) {
                            _fxRate = _currLst.Where(q => q.wCurrCode == _rec.wCurrCode && q.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily).FirstOrDefault() ?? 0;

                            if (_rec.wType == "SHARE_POINT_REMAIN") {
                                _drinkShareAmount += _rec.wAmount_Share * _fxRate ?? 0;
                                _drinkNonShareAmount += _rec.wAmount_NonShare * _fxRate ?? 0;
                            } else if (_rec.wType == "BONUS_POINT" || _rec.wType == "BF_TELB_POINT" || _rec.wType == "BF_POINT") {
                                _bfdrinkAmount += ((_rec.wAmount_Share * _fxRate ?? 0) + (_rec.wAmount_NonShare * _fxRate ?? 0));

                            } else if (_rec.wType == "BF_EXP" || _rec.wType == "BF_EXP_CARD") {
                                _bfExpAmount += ((_rec.wAmount_Share * _fxRate ?? 0) + (_rec.wAmount_NonShare * _fxRate ?? 0));
                            } else if (_rec.wType == "CUR_EXP" || _rec.wType == "CUR_EXP_CARD" || _rec.wType == "NEGPOINT_EXP") {
                                _expAmount += ((_rec.wAmount_Share * _fxRate ?? 0) + (_rec.wAmount_NonShare * _fxRate ?? 0));
                            }
                        }

                        // updating
                        _result.Where(q => q.wCageCodeIn == _rtn.wCageCodeIn).Foreach(item => item.wExpAmount = Math.Round(_expAmount, 4));
                        _result.Where(q => q.wCageCodeIn == _rtn.wCageCodeIn).Foreach(item => item.wDrinkShareAmount = Math.Round(_drinkShareAmount, 4));
                        _result.Where(q => q.wCageCodeIn == _rtn.wCageCodeIn).Foreach(item => item.wDrinkNonShareAmount = Math.Round(_drinkNonShareAmount, 4));
                        _result.Where(q => q.wCageCodeIn == _rtn.wCageCodeIn).Foreach(item => item.wBFDrinkAmount = Math.Round(_bfdrinkAmount, 4));
                        _result.Where(q => q.wCageCodeIn == _rtn.wCageCodeIn).Foreach(item => item.wBFExpAmount = Math.Round(_bfExpAmount, 4));
                    }


                    foreach (Data.DataContext.WebApiContext.GetAgentSummary_AmountByCageResult _comp in _result.Where(q => q.wCompNo != 0).ToList()) {
                        _commission = 0;
                        _rolling = 0;
                        foreach (Data.DataContext.WebApiContext.GetMthEndCommResult _rec in _result_MthEndComm.Where(q => q.wCompNo == _comp.wCompNo).ToList()) {
                            _fxRate = _currLst.Where(q => q.wCurrCode == _rec.wCurrCode && q.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily).FirstOrDefault() ?? 0;
                            _commission += ((_rec.wCurTotComm ?? 0) * _fxRate);
                            _rolling += (((_rec.wC_Roll + _rec.wI_Roll + _rec.wCI_Roll + _rec.wS_Roll + _rec.wMI_Roll) ?? 0) * _fxRate);
                        }
                        _result.Where(q => q.wCompNo == _comp.wCompNo).Foreach(item => item.wCommAmount = Math.Round(_commission, 4));
                        _result.Where(q => q.wCompNo == _comp.wCompNo).Foreach(item => item.wRollingAmount = Math.Round(_rolling, 4));
                    }

                    _result.Where(q => q.wCompNo == 0).Foreach(item => item.wExpAmount = _result.Where(q => q.wCompNo != 0).Sum(s => s.wExpAmount));
                    _result.Where(q => q.wCompNo == 0).Foreach(item => item.wDrinkShareAmount = _result.Where(q => q.wCompNo != 0).Sum(s => s.wDrinkShareAmount));
                    _result.Where(q => q.wCompNo == 0).Foreach(item => item.wDrinkNonShareAmount = _result.Where(q => q.wCompNo != 0).Sum(s => s.wDrinkNonShareAmount));
                    _result.Where(q => q.wCompNo == 0).Foreach(item => item.wBFDrinkAmount = _result.Where(q => q.wCompNo != 0).Sum(s => s.wBFDrinkAmount));
                    _result.Where(q => q.wCompNo == 0).Foreach(item => item.wBFExpAmount = _result.Where(q => q.wCompNo != 0).Sum(s => s.wBFExpAmount));
                    _result.Where(q => q.wCompNo == 0).Foreach(item => item.wCommAmount = _result.Where(q => q.wCompNo != 0).Sum(s => s.wCommAmount));
                    _result.Where(q => q.wCompNo == 0).Foreach(item => item.wRollingAmount = _result.Where(q => q.wCompNo != 0).Sum(s => s.wRollingAmount));
                }

                var _agentLst = _webApiInfo.GetAgentByCode(new GetAgentByCodeRt() { pAgentCode = __agentCode, pLineGrp = "" }, ref _msg);
                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("AgentCode", _agentLst.Where(q => q.wAgentCodeIn == p.wAgentCodeIn).FirstOrDefault().wAgentCode),
                                            new XElement("AgentType", GetAgentType(_agentLst.Where(q => q.wAgentCodeIn == p.wAgentCodeIn).FirstOrDefault().wLineGrp)),
                                            new XElement("CompNo", p.wCompNo),
                                            new XElement("CompCName", p.wCompCName),
                                            new XElement("IOUAmount", p.wIOUAmount),
                                            new XElement("IOUExpireAmount", p.wIOUExpireAmount),
                                            new XElement("BAmount", p.wBAmount),
                                            new XElement("IAmount", p.wIAmount),
                                            new XElement("RollingAmount", p.wRollingAmount),
                                            new XElement("ExpAmount", p.wExpAmount),
                                            new XElement("DrinkShareAmount", p.wDrinkShareAmount),
                                            new XElement("DrinkNonShareAmount", p.wDrinkNonShareAmount),
                                            new XElement("BFDrinkAmount", p.wBFDrinkAmount),
                                            new XElement("BFExpAmount", p.wBFExpAmount),
                                            new XElement("CommAmount", p.wCommAmount),
                                            new XElement("CageCName", p.wCageCName)
                                            ));
                }
            }
        }

        private int GetAgentType(string linegrp) {
            string[] _extLine = _webApiInfo.GetCompanyLineGrp().Where(q => q.wExpireYearMth == "").ToList().Select(q => q.wLineGrp).Distinct().ToArray();
            if (linegrp == "X" || linegrp == "Z") {
                return 2;
            } else if (_extLine.Contains(linegrp)) {
                return 3;
            } else
                return 1;
        }

        private void GetBAmount() {
            if ((string.IsNullOrEmpty(__agentCode) && string.IsNullOrEmpty(__cardNo)) || __yearMth.Length != 6 || __compNo == 0) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetChipTranByAgentCodeCage(new GetChipTranByAgentCodeCageRt() { pAgentCode = __agentCode, pCompNo = __compNo, pType = "B", pYearMth = __yearMth }, ref __errMsg).ToList();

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
                                            new XElement("Depositor", p.wDepositor),
                                            new XElement("TranType", p.wTranType.Last()),
                                            new XElement("Amount", p.wCashChip),
                                            new XElement("CageAmount", p.wTotSetAmt_Cash),
                                            new XElement("GrpAmount", p.wGrpTotAmt_Cash),
                                            new XElement("CurDateTime", p.wCurDateTime.ToString(ConstantString.STR_DATETIME))
                                            ));
                }
            }
        }

        private void GetIAmount() {
            if ((string.IsNullOrEmpty(__agentCode) && string.IsNullOrEmpty(__cardNo)) || __yearMth.Length != 6 || __compNo == 0) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetChipTranByAgentCodeCage(new GetChipTranByAgentCodeCageRt() { pAgentCode = __agentCode, pCompNo = __compNo, pType = "B", pYearMth = __yearMth }, ref __errMsg).ToList();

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
                                            new XElement("RefNo", p.wRefNo),
                                            new XElement("Depositor", p.wDepositor),
                                            new XElement("TranType", p.wTranType.Last()),
                                            new XElement("Amount", p.wCashChip),
                                            new XElement("CurDateTime", p.wCurDateTime.ToString(ConstantString.STR_DATETIME))
                                            ));
                }
            }
        }

        private void GetIOUAmount() {
            if ((string.IsNullOrEmpty(__agentCode) && string.IsNullOrEmpty(__cardNo)) || __yearMth.Length != 6 || __compNo == 0) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                var _result = _webApiInfo.GetIOUTranByAgentCodeCage(new GetIOUTranByAgentCodeCageRt() { pAgentCode = __agentCode, pCompNo = __compNo, pYearMth = __yearMth }, ref __errMsg);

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
                                            new XElement("CurDateTime", p.wCurDateTime.ToString(ConstantString.STR_DATETIME))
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
                                            new XElement("ExpDesc", p.wExpDesc),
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
                string _agentCodeIn = string.Empty;
                if (!string.IsNullOrEmpty(__agentCode))
                    _agentCodeIn = _webApiInfo.GetAgentByCode(new GetAgentByCodeRt() { pAgentCode = __agentCode, pLineGrp = "" }, ref __errMsg).Select(q => q.wAgentCodeIn).FirstOrDefault();
                else
                    _agentCodeIn = _webApiInfo.GetAgentBySmartCard(new GetAgentBySmartCardRt() { pCardNo = __cardNo }, ref __errMsg).Select(q => q.wCageCodeIn).FirstOrDefault();

                var _result = _webApiInfo.GetBFExpense(new GetBFExpenseRt() { pLineGrp = "", pCompNo = __compNo, pCageCodeIn = __cageCodeIn, pAgentCodeIn = _agentCodeIn, pYearMth = __yearMth, pItemGrp = "DRINK", pExcludeCurMthEnd_InstSettle = "N", pIsSHRMode = "N", pLocation = "" }, ref __errMsg);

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
                var _result = _webApiInfo.GetAgentCardByCardNo(new GetAgentCardByCardNoRt() { pCardNo = __cardNo }, ref __errMsg);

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
            var _result = _webApiInfo.GetActiveAgentCard(null, ref __errMsg);

            if (!string.IsNullOrEmpty(__agentCode)) {
                _result = _result.Where(q => q.wAgentCode.Equals(__agentCode)).ToList();
                if (_webApiInfo.GetAgentByAgentCodeOnly(new GetAgentByAgentCodeOnlyRt() { pAgentCode = __agentCode, pLineGrp = "" }, ref __errMsg).Count() == 0) {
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
                                        new XElement("AgentCodeOld", p.wAgentCodeOld),
                                        new XElement("AgentType", GetAgentType(p.wLineGrp)),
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

        private void GetVwTableHeader() {
            var _result = _webApiInfo.GetTable(new GetTableRt() { pStatus = "O", pPageNumber = 1, pPageSize = int.MaxValue }, ref __errMsg).OrderBy(q => q.RowID);
            //OP#16290 [UO API] 貴賓廳返回地區 2018-02-07
            List<clsTableGroupByCompRoom> _q = (from tbl in _result
                                                group tbl by new { tbl.wCompNo, tbl.wCompCName, tbl.wCity } into grp
                                                select new clsTableGroupByCompRoom() {
                                                    wCompNo = grp.Key.wCompNo,
                                                    wCompCName = grp.Key.wCompCName,
                                                    wCity = grp.Key.wCity,
                                                    wTotalRoom = grp.Select(q => q.wRoomCName).Distinct().Count()
                                                }).ToList();

            foreach (clsTableGroupByCompRoom _data in _q) {
                _data.wTotalTable = _result.Where(q => q.wCompNo == _data.wCompNo).Count();
                _data.wIdleTable = _result.Where(q => q.wCompNo == _data.wCompNo && q.wBookingCount == 0 && q.wCustomerCount == 0).Count();
                _data.wIdleRoom = _data.wTotalRoom - _result.Where(q => q.wCompNo == _data.wCompNo && (q.wBookingCount > 0 || q.wCustomerCount > 0)).Select(q => q.wRoomCName).Distinct().Count();
            }

            if (__errCode == 0) {
                __responseXml = new XElement("result",
                                new XElement("Code", __errCode),
                                new XElement("Msg", "Success"),
                                new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                new XElement("Count", _q.Count()),
                                from p in _q
                                select new XElement("Data",
                                        new XElement("CompNo", p.wCompNo),
                                        new XElement("CompCName", p.wCompCName),//OP#16290 2018-02-07
                                        new XElement("City", p.wCity),
                                        new XElement("TotalRoom", p.wTotalRoom),
                                        new XElement("TotalTable", p.wTotalTable),
                                        new XElement("IdleRoom", p.wIdleRoom),
                                        new XElement("IdleTable", p.wIdleTable)
                                        ));
            }
        }

        private void GetVwTableDetail() {
            var _result = _webApiInfo.GetTable(new GetTableRt() { pCompNo = __compNo, pPageNumber = 1, pPageSize = int.MaxValue }, ref __errMsg).Where(q => q.wStatus == 'O').OrderBy(q => q.RowID);
            var _comp = _webApiInfo.GetCompany_ByCompNo(new CompNoAndAgentCodeInRt() { pCompNo = __compNo }, ref __errMsg).FirstOrDefault();
            if (_comp == null) {
                _comp = new Data.DataContext.WebApiContext.GetCompany_ByCompNoResult() { };
            }
            var _q = from tbl in _result
                     group tbl by new { tbl.wRoomCName } into grp
                     select new clsVIPRoom() {
                         wRoomCName = grp.Key.wRoomCName,
                         wTotalTable = grp.Count(),
                         wIdleTable = grp.Where(q => q.wBookingCount == 0 && q.wCustomerCount == 0).Count()
                     };

            if (__errCode == 0) {
                __responseXml = new XElement("result",
                                new XElement("Code", __errCode),
                                new XElement("Msg", "Success"),
                                new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                new XElement("Count", _result.Count()),
                                        new XElement("Data",
                                        new XElement("CompNo", __compNo),
                                        new XElement("CompCName", _comp.wCName),
                                        new XElement("City", _comp.wCity),//OP#16290  [UO API] 貴賓廳返回地區 2018-02-07
                                        from q in _q
                                        select new XElement("RoomData",
                                            new XElement("RoomId", q.wRoomCName),
                                            new XElement("RoomName", q.wRoomCName),
                                            new XElement("TotalTable", q.wTotalTable),
                                            new XElement("IdleTable", q.wIdleTable),
                                            from p in _result
                                            where p.wRoomCName == q.wRoomCName
                                            select new XElement("TableData",
                                                new XElement("TableId", p.wTableCodeIn),
                                                new XElement("TableName", p.wTableCName),
                                                new XElement("TableStatus", p.wCustomerCount > 0 ? "O" : (p.wBookingCount > 0 ? "B" : "A"))
                                            )
                                        )
                                    )
                                );
            }
        }

        private void GetHaveEnoughPoints() {
            if (__compNo == 0 || (string.IsNullOrEmpty(__cardNo)) || string.IsNullOrEmpty(__yearMth) || string.IsNullOrEmpty(__cardType)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else if (false) {
                // check elite card exsists
            } else {
                if (__cardType == "29" || __cardType == "30" || __cardType == "31") {
                    __cardType = "ELITE";
                } else
                    __cardType = "SUN";

                decimal _result = _webApiInfo.GetExpenseOsCreditByCard(new GetExpenseOsCreditByCardRt() { pCompNo = __compNo, pCageCodeIn = __cageCodeIn, pCardNo = __cardNo, pType = __cardType, pYearMth = __yearMth, pExpDatetime = DateTime.MinValue, pExpType = __expType, pExpense = __amount }, ref __errCode, ref __errMsg) ?? 0;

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
    }
}