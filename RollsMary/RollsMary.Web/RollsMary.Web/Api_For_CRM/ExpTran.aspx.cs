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

namespace RollsMary.Web.Api_For_CRM {
    public partial class ExpTran : System.Web.UI.Page {
        protected void Page_Load(object sender, EventArgs e) {
            NameValueCollection __valCollect = null;
            ApiUtil _util = new ApiUtil();
            WebApiLogUtil _logUtil = new WebApiLogUtil();
            Data.Infos.WebApi.WebApiInfo _WebApiInfo = new Data.Infos.WebApi.WebApiInfo();
            int? __errCode = 0;
            string __errMsg = string.Empty;
            DateTime __startCallDate = DateTime.Now;
            if (!IsPostBack) {
                string _referID = "0";
                Int64 _rowId = 0;
                int _compNo = 0;
                string _cageCodeIn = "";
                string _agentCodeIn = string.Empty;
                string _cardNo = string.Empty;
                DateTime _expDateTime = DateTime.MinValue;
                string _type = string.Empty;
                decimal _amount = 0;
                string _desc = string.Empty;
                string _expDesc = string.Empty;
                string _postData = string.Empty;
                string _voucherNo = string.Empty;
                string _manager = string.Empty;
                string _customerName = string.Empty;
                string _CRMVouncherNo = string.Empty;
                string _roomNo = string.Empty;
                DateTime _curDateTime = DateTime.UtcNow.AddHours(8);
                string _compCurr = "HKD";
                string _settleCurr = string.Empty;
                decimal _fxRateHKD_get = 0, _fxRateRMB_get = 0;
                decimal? _fxRateHKD, _fxRateRMB;
                Int32 _unit = 0;
                decimal _price = 0;
                string _extUpdBy = string.Empty;
                int _errCode = 0;
                string _errMsg = "Success";
                string _ExceptionMsg = "";
                Int64 _expRowId = -1;
                string _response = string.Empty;
                XElement _responseXml = new XElement("Empty");

                try {
                    GetCompShift_ByCompAndDateTimeResult _compShift = new GetCompShift_ByCompAndDateTimeResult();
                    string _settlePeriodCodeIn = string.Empty;
                    string _eliteCodeIn = string.Empty;
                    string _isDelete = "N";
                    DateTime _date = DateTime.UtcNow.AddHours(8);
                    __startCallDate = DateTime.Now;
                    //Wcf __wcf = new Wcf();
                    //Wcf_Sync __wcfSync = new Wcf_Sync();
                    Data.Infos.Core.CoreInfo _coreInfo = new Data.Infos.Core.CoreInfo();
                    Data.Infos.Expense.ExpenseInfo _expenseInfo = new Data.Infos.Expense.ExpenseInfo();
                    Data.Infos.WebApi.WebApiInfo _webApiInfo = new Data.Infos.WebApi.WebApiInfo();
                    Data.Infos.Master.MasterInfo _masterInfo = new Data.Infos.Master.MasterInfo();
                    try {
                        if (Request.Form.Count > 0) {
                            __valCollect = Request.Form;
                            foreach (string _key in Request.Form.AllKeys) {
                                _postData += string.Format("{0}={1}&", _key, Request.Form.GetValues(_key)[0]);
                            }
                        } else
                            __valCollect = SysUtil.Decrpt_And_Convert(Request.RawUrl, false);


                        if (__valCollect["Id"] is string) _referID = __valCollect["Id"].ToString();
                        if (__valCollect["AcsId"] is string) {
                            if (!Int64.TryParse(__valCollect["AcsId"].ToString(), out _rowId)) {
                                _errCode = 5;
                                _errMsg = "RowID Error, RowID can't be" + __valCollect["AcsId"].ToString();
                            }
                        }
                        if (__valCollect["CompNo"] is string) int.TryParse(__valCollect["CompNo"].ToString(), out _compNo);
                        if (__valCollect["AgentId"] is string) _agentCodeIn = __valCollect["AgentId"].ToString();
                        if (__valCollect["CardNo"] is string) _cardNo = __valCollect["CardNo"].ToString();
                        if (__valCollect["Type"] is string) _type = __valCollect["Type"].ToString();
                        if (__valCollect["ExpDateTime"] is string) DateTime.TryParse(__valCollect["ExpDateTime"].ToString(), out _expDateTime);
                        if (__valCollect["Amount"] is string) decimal.TryParse(__valCollect["Amount"].ToString(), out _amount);
                        if (__valCollect["Desc"] is string) _desc = __valCollect["Desc"].ToString();
                        if (__valCollect["ReferenceNo"] is string) _voucherNo = __valCollect["ReferenceNo"].ToString();
                        if (__valCollect["Manager"] is string) _manager = __valCollect["Manager"].ToString();
                        if (__valCollect["CRMReferenceNo"] is string) _CRMVouncherNo = __valCollect["CRMReferenceNo"].ToString();
                        if (__valCollect["RoomNo"] is string) _roomNo = __valCollect["RoomNo"].ToString();
                        if (__valCollect["CustName"] is string) _customerName = __valCollect["CustName"].ToString();
                        if (__valCollect["FxRateHKD"] is string) decimal.TryParse(__valCollect["FxRateHKD"].ToString(), out _fxRateHKD_get);
                        if (__valCollect["FxRateRMB"] is string) decimal.TryParse(__valCollect["FxRateRMB"].ToString(), out _fxRateRMB_get);
                        if (__valCollect["ExpDesc"] is string) _expDesc = __valCollect["ExpDesc"].ToString();
                        if (__valCollect["Unit"] is string) int.TryParse(__valCollect["Unit"].ToString(), out _unit);
                        if (__valCollect["Price"] is string) decimal.TryParse(__valCollect["Price"].ToString(), out _price);
                        if (__valCollect["ExtUpdBy"] is string) _extUpdBy = __valCollect["ExtUpdBy"].ToString();
                        if (__valCollect["IsDelete"] is string) _isDelete = __valCollect["IsDelete"].ToString();

                        _settleCurr = "";

                        //ExpDateTime set to wDate Directly
                        //_expDateTime = _expDateTime.Date.AddHours(12);
                        //_expDateTime = _expDateTime.Date;

                        _util.HttpContextCurrentAppSet("gbFromUO", "Y");

                        if (_expDateTime.Hour < 8) {
                            _date = _expDateTime.AddDays(-1).Date;
                        } else {
                            _date = _expDateTime.Date;
                        }

                        //RollsMary.Data.WS_CRM.SCCRMAPISoapClient _wsCRM = new RollsMary.Data.WS_CRM.SCCRMAPISoapClient();
                        _response = _webApiInfo.WS_CRM_IsExpenseExist(_referID);
                    } catch (Exception ex) {
                        _errCode = 3;
                        _errMsg = "Unhandled IIS exception";
                        _ExceptionMsg = ex.Message + ex.StackTrace;
                    }


                    if (_response != "1") {
                        _errCode = 99;
                        _errMsg = "GUID validation error:" + _response;
                    } else if (_errCode > 0) {
                        // Already Has Error;
                    } else if (_isDelete == "Y") {

                        //----Delete Function
                        //----if success return RowID

                        /* ---Check List---
                         * Check RowID
                         * Check Record Exists
                         * Check wExpGroup = CRM
                         * Check Month END Exists and Amount != 0
                         */

                        #region Delete Function

                        //Check RowID 
                        if (_rowId <= 0) {
                            _errCode = 6;
                            _errMsg = _rowId.ToString() + " does not exists";
                            goto ErrorHandle;
                        }

                        //Get Row Record
                        List<GetExpTranByRowId_ForCRMResult> _qExpTran =
                            _webApiInfo.GetExpTranByRowId_ForCRM(new GetExpTranByRowId_ForCRMRt() { pRowId = _rowId, pReferId = _referID }, ref _errMsg);

                        //Check Record Exists
                        if (!_qExpTran.Any()) {
                            _errCode = 6;
                            _errMsg = _rowId.ToString() + " does not exists";
                            goto ErrorHandle;
                        }

                        GetExpTranByRowId_ForCRMResult _data = _qExpTran.FirstOrDefault();

                        //Check wExpGroup = CRM
                        if (_data.wExpGroup != "CRM") {
                            _errCode = 8;
                            _errMsg = _rowId.ToString() + " Not CRM Record";
                            goto ErrorHandle;
                        }

                        //Check Month End and Amount > 0
                        string _locationGrp = _data.wLocationGrp;
                        _settlePeriodCodeIn = _data.wPeriodCodeIn;
                        _agentCodeIn = _data.wAgentCodeIn;

                        Boolean _isMonthEndExist = (_data.wIsMonthEndExist ?? 0) == 0 ? false : true;

                        if (_isMonthEndExist == true && _data.wAmount != 0) {
                            _errCode = 9;
                            _errMsg = "Month End already existed (can't Delete)" + " (" + _locationGrp + ")";
                            goto ErrorHandle;
                        }

                        //Run Delete
                        try {
                            List<GetExpTranByRowId_ForCRMResult> _Lst = new List<GetExpTranByRowId_ForCRMResult>();
                            _Lst.Add(_data);
                            _WebApiInfo.SetExpTran(new SetExpTranRt() { pData = _Lst, bActionType = 'D' }, ref __errCode, ref __errMsg);// _data class 等同於 eExpTran 這個 table 的 class 但我加多了兩個 field.. wLocationGrp 和，wIsMonthEndExist 可以去掉.. need to do
                        } catch (Exception ex) {
                            _errCode = 4;
                            _errMsg = "Unhandled DB exception";
                            _ExceptionMsg = ex.InnerException != null ? ex.InnerException.Message : "" + Environment.NewLine + ex.Message + ex.StackTrace + Environment.NewLine + Environment.NewLine;
                        }

                        //Return RowID
                        _expRowId = _rowId;
                        goto ErrorHandle;

                        #endregion

                    } else if (string.IsNullOrEmpty(_agentCodeIn)) {
                        //Check for elite
                        // Remark For Thomas No Need Check and Add wEliteCodeIn ** Request By Jay (spqGetEliteCustInfo  EDMX parameter Not Match SP)
                        //var _qElite = __wcf.GetEliteCustInfo("", _cardNo, "", "", "", "").Where(q => q.wStatus == "ACTIVE" && q.wCardStatus == "ACTIVE");
                        //if (_qElite.Count() == 0) {
                        //    _errCode = 4;
                        //    _errMsg = "Elite Card No Not Exists";
                        //}
                        //else {
                        //    _eliteCodeIn = _qElite.First().wEliteCodeIn;
                        //    _agentCodeIn = _qElite.First().wAgentCodeIn;
                        //}
                        ///////////////////////////////////////////////////////////////////////////////////////////////////
                    }
                    _webApiInfo.CheckCompNoAndAgentCodeIn(new CompNoAndAgentCodeInRt() { pCompNo = _compNo, pAgentCodeIn = _agentCodeIn }, ref _errCode, ref _errMsg);

                    if (_errCode == 0) {
                        var _shiftAndPeriod = _webApiInfo.GetCompShift_ByCompAndDateTime(new CompNoDateTimeRt() { pCompNo = _compNo, pDateTime = _expDateTime.Date }, ref _errMsg);
                        if (_shiftAndPeriod.Any()) {
                            _compShift = _shiftAndPeriod.FirstOrDefault();
                            _settlePeriodCodeIn = _webApiInfo.GetSettlePeriod_ByCompAndDateTime(new CompNoDateTimeRt() { pCompNo = _compNo, pCageCodeIn = _cageCodeIn, pDateTime = _expDateTime.Date }, ref _errMsg)
                                .FirstOrDefault().wPeriodCodeIn;
                        } else {
                            _compShift = new GetCompShift_ByCompAndDateTimeResult() { wDate = _expDateTime.Date, wShift = '1' };
                            string _fromCRM = "N";
                            if (_util.HttpContextCurrentAppGet("gbFromCRM") != null)
                                _fromCRM = _util.HttpContextCurrentAppGet("gbFromCRM").ToString();

                            _webApiInfo.GetPeriodCodeIn(
                                 new GetPeriodCodeInRt() {
                                     pMainCompNo = _util.GetCompMainNo(),
                                     pCompNo = _compNo,
                                     bCageCodeIn = _cageCodeIn,
                                     pFromCRM = _fromCRM,
                                     pInputDate = _expDateTime.Date,
                                     pInputTime = null
                                 }, ref _settlePeriodCodeIn, ref _errMsg);
                        }

                        if (_settlePeriodCodeIn == "") {
                            _errCode = 8;
                            _errMsg = "Settle Period CodeIn not exists";
                            goto ErrorHandle;
                        }

                        //__wcf.HttpContextCurrentAppSet("gbCompMainNo", _compNo);
                        List<GetExpTranByRowId_ForCRMResult> _qExpTran =
                            _webApiInfo.GetExpTranByRowId_ForCRM(new GetExpTranByRowId_ForCRMRt() { pRowId = _rowId, pReferId = _referID }, ref _errMsg);

                        if (_qExpTran.Any() && _rowId <= 0) {
                            _rowId = _qExpTran.FirstOrDefault().RowID; // some time Rollex create expense at first call but return fail to CRM, so second call after fail, the parameter of ReferID existed but rowid =0
                        }
                        //
                        string _expTypeCode = string.Empty;
                        string _expCode = string.Empty;
                        string _expTargetCode = string.Empty;
                        ExpTypeMapping(_type, ref _expTypeCode, ref _expCode, ref _expTargetCode);

                        // check the month end process or not
                        int? _isMontExist = 0;
                        string _locationGrp = _qExpTran.FirstOrDefault().wLocationGrp;
                        _webApiInfo.CheckMonthEndExist(new CheckMonthEndExistRt() { pAgentCodeIn = _agentCodeIn, pPeriodCodeIn = _settlePeriodCodeIn, pLocationGrp = _locationGrp }, ref _isMontExist, ref _errMsg);
                        Boolean _isMonthEndExist = (_isMontExist ?? 0) == 1 ? true : false;

                        string _isEnable_ImportCRMExp_AfterMthEnd = "N";
                        List<GetSysTable_ByItemCodeResult> _itemCodeResult =
                            _webApiInfo.GetSysTable_ByItemCode(new GetSysTable_ByItemCodeRt() { pItemCode = "IS_ENABLE_IMPORTCRMEXP_AFTERMTHEND" }, ref _errMsg);

                        if (_itemCodeResult.Any())
                            _isEnable_ImportCRMExp_AfterMthEnd = _itemCodeResult.FirstOrDefault().wValue ?? "N";

                        if (_isMonthEndExist == true) {
                            if (_isEnable_ImportCRMExp_AfterMthEnd == "N") {
                                if (_rowId > 0) {   //update  (can't update CompNo, AgentId, ExpDateTime, Amount if month end existed)
                                    if (_qExpTran.Any()) {
                                        GetExpTranByRowId_ForCRMResult _expRec = _qExpTran.FirstOrDefault();
                                        if (_expRec.wCompNo != _compNo || _expRec.wAgentCodeIn != _agentCodeIn || _expRec.wPeriodCodeIn != _settlePeriodCodeIn ||
                                                    _expRec.wAmount != _amount) {
                                            _errCode = 7;
                                            _errMsg = "Month End already existed (can't change any related grpFooter)" + " (" + _locationGrp + ")";
                                            goto ErrorHandle;
                                        }
                                    }
                                } else {    // add
                                    _errCode = 6;
                                    _errMsg = "Month End already existed (can't add expense)" + " (" + _locationGrp + ")";
                                    goto ErrorHandle;
                                }
                            }
                        }

                        // Check 海外廳 all expense's settle currency (HKD/RMB) is same valid the same period
                        List<GetCompany_ByCompNoResult> _qComp = _webApiInfo.GetCompany_ByCompNo(new CompNoAndAgentCodeInRt() { pCompNo = _compNo }, ref _errMsg);
                        if (_qComp.Any()) {
                            _compCurr = _qComp.FirstOrDefault().wCurrCode;
                        }

                        List<GetExpTranByRowId_ForCRMResult> _expTranRec = new List<GetExpTranByRowId_ForCRMResult>();

                        //if (_settleCurr == "") {
                        //    _expTranRec = __wcf.GetEExpTran().Where(q => q.wAgentCodeIn == _agentCodeIn && q.wCompNo == _compNo && q.wPeriodCodeIn == _settlePeriodCodeIn 
                        //                                                && q.wSettleCurrCode != null).ToList();
                        //} 
                        //else {
                        //    _expTranRec = __wcf.GetEExpTran().Where(q => q.wAgentCodeIn == _agentCodeIn && q.wCompNo == _compNo && q.wPeriodCodeIn == _settlePeriodCodeIn
                        //                                                && q.wSettleCurrCode != _settleCurr).ToList();
                        //}
                        //if (_expTranRec.Count() > 0) {
                        //    _errCode = 7;
                        //    _errMsg = "Settle Currency must be same at Same Period";
                        //    goto ErrorHandle;
                        //}

                        //
                        _fxRateHKD = _fxRateHKD_get;
                        _fxRateRMB = _fxRateRMB_get;
                        if (_fxRateHKD == 0) _fxRateHKD = null;
                        if (_fxRateRMB == 0) _fxRateRMB = null;
                        //
                        GetExpTranByRowId_ForCRMResult _data = new GetExpTranByRowId_ForCRMResult();
                        try {
                            if (_rowId > 0) {
                                if (!_qExpTran.Any()) {
                                    _errCode = 6;
                                    _errMsg = _rowId.ToString() + " does not exists";
                                    return;
                                }

                                _data = _qExpTran.FirstOrDefault();
                                _data.wCompNo = _compNo;
                                _data.wCurDateTime = _expDateTime;
                                _data.wDate = _expDateTime.Date;
                                _data.wShift = '1';
                                _data.wPeriodCodeIn = _settlePeriodCodeIn;
                                _data.wAgentCodeIn = _agentCodeIn;
                                _data.wExpTypeCode = _expTypeCode;
                                _data.wExpTargetCode = _expTargetCode;
                                _data.wExpCode = _expCode;
                                _data.wVoucherDt = _expDateTime.Date;
                                _data.wExpDesc = _expDesc;
                                _data.wPrice = _price;
                                _data.wUnit = _unit;
                                _data.wAmount = _amount;
                                _data.wRemark = _desc;
                                _data.wEliteCodeIn = _eliteCodeIn; //get EliteCodeIn FROM _cardNo, should hv a sp
                                _data.wReferId = _referID;
                                _data.wVoucherNo = _voucherNo;
                                _data.wRoomNo = _roomNo;
                                _data.wReferUpdBy = _manager;
                                _data.wCustName = _customerName;
                                _data.wFxRateHKD = _fxRateHKD;
                                _data.wFxRateRMB = _fxRateRMB;
                                _data.wUpdDt = DateTime.UtcNow.AddHours(8);
                                _data.wExtUpdBy = _extUpdBy;

                                //__wcf.UpdateEExpTran(_data); // need to do
                                List<GetExpTranByRowId_ForCRMResult> _Lst = new List<GetExpTranByRowId_ForCRMResult>();
                                _Lst.Add(_data);
                                _WebApiInfo.SetExpTran(new SetExpTranRt() { pData = _Lst, bActionType = 'U' }, ref __errCode, ref __errMsg);
                            } else {

                                _data = new GetExpTranByRowId_ForCRMResult() {
                                    RowID = _rowId,
                                    wCompNo = _compNo,
                                    wCurDateTime = _expDateTime,
                                    wDate = _expDateTime.Date,
                                    wShift = '1',
                                    wPeriodCodeIn = _settlePeriodCodeIn,
                                    wAgentCodeIn = _agentCodeIn,
                                    wExpTypeCode = _expTypeCode,
                                    wExpTargetCode = _expTargetCode,
                                    wExpCode = _expCode,
                                    wVoucherDt = _expDateTime.Date,
                                    wCurCode = _compCurr,
                                    wExpDesc = _expDesc,
                                    wPrice = _price,
                                    wUnit = _unit,
                                    wAmount = _amount,
                                    wRemark = _desc,
                                    wEliteCodeIn = _eliteCodeIn,
                                    wExpGroup = "CRM",
                                    wReferId = _referID,
                                    wVoucherNo = _voucherNo,
                                    wDeductType = "",
                                    wExpType = "I",
                                    wCardCodeIn = "",
                                    wRoomNo = _roomNo,
                                    wReferUpdBy = _manager,
                                    wCustName = _customerName,
                                    wFxRateHKD = _fxRateHKD,
                                    wFxRateRMB = _fxRateRMB,
                                    wUpdDt = DateTime.UtcNow.AddHours(8),
                                    wExtUpdBy = _extUpdBy,
                                    wIsAdj = 'N',
                                    wUpdBy = 1000001713
                                };

                                //__wcf.InsertEExpTran(_data); // need to do
                                List<GetExpTranByRowId_ForCRMResult> _Lst = new List<GetExpTranByRowId_ForCRMResult>();
                                _Lst.Add(_data);
                                _WebApiInfo.SetExpTran(new SetExpTranRt() { pData = _Lst, bActionType = 'I' }, ref __errCode, ref __errMsg);
                            }
                        } catch (Exception ex) {
                            _errCode = 4;
                            _errMsg = "Unhandled DB exception";
                            _ExceptionMsg = ex.InnerException != null ? ex.InnerException.Message : "" + Environment.NewLine + ex.Message + ex.StackTrace + Environment.NewLine + Environment.NewLine;
                        }

                        try {
                            _expRowId = _data.RowID;
                        } catch (Exception ex) {
                            _errCode = 5;
                            _errMsg = "RowID Error";
                            _ExceptionMsg = ex.InnerException != null ? ex.InnerException.Message : "" + Environment.NewLine + ex.Message + ex.StackTrace + Environment.NewLine + Environment.NewLine;
                        }
                    }

                    ErrorHandle:
                    if (_errCode != 0) {
                        _responseXml = new XElement("result",
                                            new XElement("Code", _errCode),
                                            new XElement("Msg", _errMsg + _ExceptionMsg),
                                            new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME))
                                        );
                    } else {
                        _responseXml = new XElement("result",
                                            new XElement("Code", _errCode),
                                            new XElement("Msg", _errMsg + _ExceptionMsg),
                                            new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                            new XElement("Data",
                                                new XElement("TranId", _expRowId))
                                        );
                    }

                    Data.Infos.Base.BaseInfo _baseInfo = new Data.Infos.Base.BaseInfo();
                    //Data.RequestModels.Base.WriteApiLogRt _log = new Data.RequestModels.Base.WriteApiLogRt() {
                    //    pCompNo = 98,
                    //    pApiName = Path.GetFileName(Request.Path).Replace(".aspx", ""),
                    //    pSrc = "CRM",
                    //    pPostData = _postData,
                    //    pTranType = "I",
                    //    pFailCnt = 0,
                    //    pStatus = "O",
                    //    pQueryStr = SysUtil.Decrpt_And_ConvertToString(Request.RawUrl, false),
                    //    pResponse = _ExceptionMsg + _responseXml.ToString(),
                    //    pReferRID = _expRowId
                    //};

                    //int? _errorCode = null;
                    //_baseInfo.WriteApiLog(_log, ref _errorCode, ref _errMsg);

                    //LogApi
                    _logUtil.LogApi("API_CRM", "ExpTran", "ExpTran", __startCallDate, __valCollect, _ExceptionMsg + _responseXml.ToString());

                    Response.Write(_responseXml.ToString());
                } catch (Exception ex) {
                    _errCode = 4;
                    _errMsg = "Unhandled exception";
                    _ExceptionMsg = ex.InnerException != null ? ex.InnerException.Message : "" + Environment.NewLine + ex.Message + ex.StackTrace + Environment.NewLine + Environment.NewLine;
                    _responseXml = new XElement("result",
                                                  new XElement("Code", _errCode),
                                                  new XElement("Msg", _errMsg + _ExceptionMsg),
                                                  new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));

                    //LogApi
                    _logUtil.LogApi("API_CRM", "ExpTran", "ExpTran", __startCallDate, __valCollect, string.Empty, ex);

                    //Return
                    Response.Write(_responseXml.ToString());
                }
            }
        }

        private void ExpTypeMapping(string pValue, ref string pExpTypeCode, ref string pExpCode, ref string pExpTargetCode) {
            switch (pValue) {
                case "1":
                    pExpTypeCode = "HOTEL";
                    break;
                case "3":
                    pExpTypeCode = "CAR";
                    break;
                case "4":
                    pExpTypeCode = "DRINK";
                    break;
                case "5":
                    pExpTypeCode = "SHIP";
                    break;
                case "6":
                    pExpTypeCode = "HP";
                    break;
                case "7": // 機票
                    pExpTypeCode = "TICKET 2";
                    pExpTargetCode = "1000000020";
                    pExpCode = "1000007993";
                    break;
                case "8": // 私人飛機
                    pExpTypeCode = "TICKET 2";
                    pExpTargetCode = "1000000020";
                    pExpCode = "1000088653";
                    break;
                case "9": // 機場VIP通道
                    pExpTypeCode = "OTHER";
                    pExpTargetCode = "1000000017";
                    pExpCode = "1000008228";
                    break;
                case "10": // 遊艇
                    pExpTypeCode = "OTHER";
                    pExpTargetCode = "1000000017";
                    pExpCode = "1000088673";
                    break;
                case "12": // 演唱會
                    pExpTypeCode = "TICKET 2";
                    pExpTargetCode = "1000000037";
                    pExpCode = "1000055923";
                    break;
                case "13": // 水舞間
                    pExpTypeCode = "TICKET 1";
                    pExpTargetCode = "1000000019";
                    pExpCode = "1000016996";
                    break;
                case "14": // 高爾夫球場
                    pExpTypeCode = "OTHER";
                    pExpTargetCode = "1000000017";
                    pExpCode = "1000049095";
                    break;
                case "15": //銀河電影院戲票
                    pExpTypeCode = "TICKET 1";
                    pExpTargetCode = "1000000019";
                    pExpCode = "1000088655";
                    break;
                case "18": //短期活動門票
                    pExpTypeCode = "TICKET 2";
                    pExpTargetCode = "1000000020";
                    pExpCode = "1000088870";
                    break;
                case "22": //流動登機服務
                    pExpTypeCode = "OTHER";
                    break;
                case "23": //房間消費
                    pExpTypeCode = "OTHER";
                    pExpTargetCode = "1000000017";
                    pExpCode = "9000006562";
                    break;
                default:
                    pExpTypeCode = "OTHER";
                    break;
            }
        }
    }
}