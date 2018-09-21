//using RollsMary.Data.DataContext.MasterContext;
//using RollsMary.Data.DataContext.StoreContext;
using RollsMary.Data.DataContext.WebApiContext;
//using RollsMary.Data.RequestModels.Core;
//using RollsMary.Data.RequestModels.Master;
//using RollsMary.Data.RequestModels.Settlement;
//using RollsMary.Data.RequestModels.Store;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.Web.Helpers;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using System.Web.UI.WebControls;
using System.Xml.Linq;

namespace RollsMary.Web.Api_For_SunCity {
    public partial class EmployeeCapitalChipTran : System.Web.UI.Page {
        //Data.Infos.Base.BaseInfo _baseInfo = new Data.Infos.Base.BaseInfo();
        //Data.Infos.Master.MasterInfo _masterInfo = new Data.Infos.Master.MasterInfo();
        Data.Infos.WebApi.WebApiInfo _webApiInfo = new Data.Infos.WebApi.WebApiInfo();
        //Data.Infos.Core.CoreInfo _coreInfo = new Data.Infos.Core.CoreInfo();
        //Data.Infos.Store.StoreInfo _storeInfo = new Data.Infos.Store.StoreInfo();
        //Data.Infos.Settlement.SettlementInfo _settleInfo = new Data.Infos.Settlement.SettlementInfo();
        //Wcf __wcf = new Wcf();
        NameValueCollection __valCollect;

        XElement __responseXml = new XElement("Empty");
        ApiUtil _util = new ApiUtil();
        List<GetMonthlyInterestResult> __changeset;
        //List<vwChipTran> __submitChipLst = new List<vwChipTran>();
        //List<vwIOUPenalty> __submitIOUPenaltyLst = new List<vwIOUPenalty>();
        //vwChipTran __transferTo;
        private bool __isMonthlySendInterest = true;
        int? __errCode = 0;
        string __errMsg = string.Empty;

        string __systemId = string.Empty;
        string __licenseKey = string.Empty;
        string __apiName = string.Empty;
        string __agentcodeIn = string.Empty;
        string __guid = "";
        long __updatedBy = 1;
        GetAgentByLineGrpResult __agent;
        GetCompanyResult __company;
        string __periodCodeIn = string.Empty;
        string __postData = string.Empty;
        string __inputShift = string.Empty;
        string __cageCodeIn = string.Empty;
        string __userLineGrp = string.Empty;
        string __DebutAgentCodeIn = "";
        string __DebutAgentCName = "";
        DateTime? __inputDate = DateTime.UtcNow.AddHours(8);
        DateTime __curDateTime = DateTime.UtcNow.AddHours(8);
        DateTime __curDateTimeLastSecond = DateTime.UtcNow.AddHours(8).AddSeconds(-1);
        DateTime __adjOrgDate;

        int pCompanyNo = -1;
        string pCageCodeIn = "";

        string pCustomerName = string.Empty;
        string pRemark = string.Empty;
        string pAgentCodeIn = string.Empty;
        string pRefNo = string.Empty;
        string pUserID = string.Empty;
        string pStatus = string.Empty;
        string pFunctionCode = string.Empty;
        string pActionType = string.Empty;
        string pActionCode = string.Empty;
        string pMachineName = string.Empty;
        string pActionAgentCodeIn = string.Empty;
        string pLoginID = string.Empty;



        DateTime pOrgDate = DateTime.UtcNow.AddHours(8);
        DateTime pInterestDate = DateTime.UtcNow.AddHours(8);
        decimal pFxRate = -1;
        decimal pRate = 1;
        decimal pAmount = -1;
        int __totalCount = 0;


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
                    } else {
                        __valCollect = SysUtil.Decrpt_And_Convert(Request.RawUrl, false);
                    }

                    if (__valCollect["systemId"] is string) __systemId = __valCollect["systemId"].ToString();
                    if (__valCollect["licenseKey"] is string) __licenseKey = __valCollect["licenseKey"].ToString();
                    if (__valCollect["apiName"] is string) __apiName = __valCollect["apiName"].ToString();
                    if (__valCollect["customerName"] is string) pCustomerName = __valCollect["customerName"].ToString();
                    if (__valCollect["companyNo"] is string) int.TryParse(__valCollect["companyNo"].ToString(), out pCompanyNo);
                    if (__valCollect["amount"] is string) decimal.TryParse(__valCollect["amount"].ToString(), out pAmount);
                    if (__valCollect["remark"] is string) pRemark = __valCollect["remark"].ToString();
                    if (__valCollect["refNo"] is string) pRefNo = __valCollect["refNo"].ToString();
                    if (__valCollect["fxRate"] is string) decimal.TryParse(__valCollect["fxRate"].ToString(), out pFxRate);
                    // if (__valCollect["rate"] is string) decimal.TryParse(__valCollect["rate"].ToString(), out pRate);
                    if (__valCollect["orgDate"] is string) DateTime.TryParse(__valCollect["orgDate"].ToString(), out pOrgDate);
                    if (__valCollect["userid"] is string) pUserID = __valCollect["userid"].ToString();
                    if (__valCollect["interestDate"] is string) DateTime.TryParse(__valCollect["interestDate"].ToString(), out pInterestDate);
                    if (__valCollect["status"] is string) pStatus = __valCollect["status"].ToString();
                    if (__valCollect["functionCode"] is string) pFunctionCode = __valCollect["functionCode"].ToString();
                    if (__valCollect["actionType"] is string) pActionType = __valCollect["actionType"].ToString();
                    if (__valCollect["actionCode"] is string) pActionCode = __valCollect["actionCode"].ToString();
                    if (__valCollect["machineName"] is string) pMachineName = __valCollect["machineName"].ToString();
                    if (__valCollect["actionAgentCodeIn"] is string) pActionAgentCodeIn = __valCollect["actionAgentCodeIn"].ToString();
                    if (__valCollect["loginID"] is string) pLoginID = __valCollect["loginID"].ToString();

                    //WriteApiLogRt _log = new WriteApiLogRt() {
                    //    pCompNo = 99,
                    //    pApiName = __apiName,
                    //    pSrc = "SunCity",
                    //    pPostData = _postData,
                    //    pTranType = "I",
                    //    pFailCnt = 0,
                    //    pStatus = "O",
                    //    pQueryStr = SysUtil.Decrpt_And_ConvertToString(Request.RawUrl, false),
                    //    //wCurDateTime = DateTime.UtcNow.AddHours(8),
                    //    //wSrc = "SunCity",
                    //    //wTranType = "I",
                    //    //wApiName = __apiName,
                    //    //wQueryStr = Util.Decrpt_And_ConvertToString(Request.RawUrl, false),
                    //    //wPostData = _postData,
                    //    //wFailCnt = 0
                    //};

                    if (SysUtil.IsApiLicense_Ok(__systemId, __licenseKey) || true) {

                        _util.HttpContextCurrentAppSet("gbFromSC", "Y");
                        _util.HttpContextCurrentAppSet("gbCompMainNo", pCompanyNo);
                        var _qUsr = _webApiInfo.GetMUser(new GetMUser_WebApiRt() { pLineGrp = "", pRoleCd = "", pStatus = "" }, ref __errMsg).Where(q => q.wUsrId == pUserID && q.wStatus == "ACTIVE");
                        if (_qUsr.Any() && pUserID != "" && __apiName != "CheckActionAuthority") {

                            //__updatedBy = int.Parse(__wcf.GetMSysTableByItemCode("EMPLOYEECHIPTRAN_UPDATEDBY").FirstOrDefault().wValue);
                            __updatedBy = _qUsr.FirstOrDefault().RowID;
                            __userLineGrp = _qUsr.FirstOrDefault().wLineGrp;
                            __agentcodeIn = _webApiInfo.GetSysTable_ByItemCode(new GetSysTable_ByItemCodeRt() { pItemCode = "EMPLOYEECHIPTRAN_AGENTCODEIN" }, ref __errMsg).FirstOrDefault().wValue;

                            long? _userRid = 0;
                            long? _padRid = 0;
                            if (_util.HttpContextCurrentAppGet("gbUserRid") != null) {
                                _userRid = Convert.ToInt64(_util.HttpContextCurrentAppGet("gbUserRid"));
                            }
                            if (_util.HttpContextCurrentAppGet("gbFromIPadUserRid") != null) {
                                _padRid = Convert.ToInt64(_util.HttpContextCurrentAppGet("gbFromIPadUserRid"));
                            }
                            try {
                                __agent = _webApiInfo.GetAgentByLineGrp(new GetAgentByLineGrpRt() { pLineGrp = "Z", pUserRid = _userRid, pFromIPadUserRid = _padRid }, ref __errMsg).Where(q => q.wAgentCodeIn == __agentcodeIn && q.wType == "AGENT" && q.wStatus == 'A').SingleOrDefault();
                                __company = _webApiInfo.GetCompany(new GetCompanyRt() { pLocation = String.Empty, bPageNum = 1, bPageSize = int.MaxValue, pCName = String.Empty }, ref __errMsg).Where(q => q.wCompNo == pCompanyNo).SingleOrDefault();
                                __cageCodeIn = _webApiInfo.GetCageByCompNoLst(new GetCageByCompNoLstRt() { pCompNo = __company.wCompNo }, ref __errMsg).FirstOrDefault().wCageCodeIn;
                                __inputShift = _webApiInfo.GetCompShiftV2(new GetCompShiftV2Rt() { pCompMainNo = pCompanyNo, pCompNo = pCompanyNo, pCageCodeIn = __cageCodeIn, pCreateRec = "N", pLineGrp = "", pAutoCreate = "N" }, ref __errMsg).Select(s => s.wInputShift).FirstOrDefault() ?? "";
                                __inputDate = _webApiInfo.GetCompShiftV2(new GetCompShiftV2Rt() { pCompMainNo = pCompanyNo, pCompNo = pCompanyNo, pCageCodeIn = __cageCodeIn, pCreateRec = "N", pLineGrp = "", pAutoCreate = "N" }, ref __errMsg).Select(s => s.wInputDate).FirstOrDefault() ?? null;

                                string _fromCRM = "N";
                                if (_util.HttpContextCurrentAppGet("gbFromCRM") != null)
                                    _fromCRM = _util.HttpContextCurrentAppGet("gbFromCRM").ToString();

                                _webApiInfo.GetPeriodCodeIn(
                                     new GetPeriodCodeInRt() {
                                         pMainCompNo = _util.GetCompMainNo(),
                                         pCompNo = pCompanyNo,
                                         bCageCodeIn = __cageCodeIn,
                                         pFromCRM = _fromCRM,
                                         pInputDate = __curDateTime,
                                         pInputTime = __curDateTime
                                     }, ref __periodCodeIn, ref __errMsg);

                            } catch (Exception ex) {
                                __errCode = 2;
                                __errMsg = ex.Message;
                            }

                            switch (__apiName) {
                                // 取員工月息存卡
                                case "ChipTran":
                                    getEmployeeChipTran();
                                    break;

                                // 加月息單
                                case "MonthlyInterestTranIn":
                                    getEmployeeCapitalTran();
                                    break;
                                // Cancel月息單
                                case "MonthlyInterestTranOut":
                                    getEmployeeCapitalTran(0);
                                    break;
                                // 顯示員工月息派發
                                case "MonthlyInterestList":
                                    getMonthlyInterestList();
                                    break;
                                // 確認員工月息派發
                                case "MonthlyInterestConfirm":
                                    getMonthlyInterestProcess("A");
                                    break;
                                // 取消員工月息派發
                                case "MonthlyInterestVoid":
                                    getMonthlyInterestProcess("S");
                                    break;
                                default:
                                    break;
                            }
                        } else if (__apiName == "CheckActionAuthority") {//二次授權是要獲取loginID，不需要判斷pUserID
                            //二次授權
                            GetCheckActionAuthority();
                        } else {
                            __errCode = 3;
                            __errMsg = "User ID Not Found";
                        }
                    } else {
                        __errCode = 1;
                        __errMsg = "No Access Right";
                    }

                    if (__errCode != 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", __errMsg),
                                        new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                        new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName)
                                        );
                    }

                    //_log.pResponse = __responseXml.ToString();

                    //_webApiInfo.WriteApiLog(_log, ref __errCode, ref __errMsg);

                    //Log
                    _logUtil.LogApi("API_SC", "EmployeeCapitalChipTran", __apiName, __startCallDate, __valCollect, __responseXml);
                    Response.Write(__responseXml.ToString());
                } catch (Exception ex) {
                    string _responseStr = "[Err]" + ex.Message + "\r\n" + ex.StackTrace + "\r\n";
                    Response.Write(string.Format("{0}\t{1}\r\n{2}\r\n\r\n", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME), "", _responseStr));
                    _logUtil.LogApi("API_SC", "EmployeeCapitalChipTran", __apiName, __startCallDate, __valCollect, string.Empty, ex);
                }
            }
        }

        private void getEmployeeCapitalTran(int transactionType = 1) {
            string _chipTranToken = string.Empty;
            string _sysRemark = string.Empty;

            try {
                TransferCentreUtil _tranUtil = new TransferCentreUtil();
                RollsMary.Data.DataContext.BaseContext.SetTransferCentreResult _insertedTran = new Data.DataContext.BaseContext.SetTransferCentreResult();
                if (pCompanyNo > 0 && pAmount > 0 && !string.IsNullOrEmpty(pCustomerName)) {
                    decimal _fxRate = pFxRate > -1 ? pFxRate : _webApiInfo.GetCurrRate(__company.wCurrCode); //fxrate to HKD
                    // 加月息單
                    if (transactionType == 1) {
                        /* Hard code 18 號為計息日,
                           如果pass 入來 pOrgDate.day > 本月18, 應當 next month  18號  ===>  (Current YearMth+ 1) /18 00:00:00.0000000
                           如果pass 入來 pOrgDate.day 是本月(1 to 18)號, set to 本月 18,   Current YearMth /18 00:00:00.0000000 
                          
                       */
                        if (pOrgDate.Day >= 1 && pOrgDate.Day <= 18) {
                            __adjOrgDate = Convert.ToDateTime(pOrgDate.Year.ToString() + "-" + pOrgDate.Month.ToString() + "-18 00:00:00");
                        } else if (pOrgDate.Day > 18) {
                            __adjOrgDate = Convert.ToDateTime(pOrgDate.Year.ToString() + "-" + pOrgDate.Month.ToString() + "-01 00:00:00");
                            __adjOrgDate = __adjOrgDate.AddMonths(1);
                            __adjOrgDate = Convert.ToDateTime(__adjOrgDate.Year.ToString() + "-" + __adjOrgDate.Month.ToString() + "-18 00:00:00");
                        }

                        _sysRemark = "[存入月息單 " + __company.wCurrCode + " " + string.Format(ConstantString.STR_AMT_FORMAT_SMS, pAmount / 10000) + "萬]" + (pRemark != "" ? "\r\n" : "") + pRemark;
                        RollsMary.Web.Models.TransferCentreModel pTCM = new RollsMary.Web.Models.TransferCentreModel();
                        TransferModel pTM = new TransferModel();
                        //pTM.wFuncCd = FunctionCd;
                        pTM.TransferDtl = new List<TransferModelDtl>();
                        // pTM.wCustomerRid = UcCustomerVM.wCustomerRID;
                        pTM.wDepositor = pCustomerName;
                        pTM.wAgentCodeIn = __agent.wAgentCodeIn;
                        pTM.wCheckGuid = 'N';
                        pTM.wUpdBy = __updatedBy;
                        int _tmpDtlCount = 1;
                        #region Gen FROM Record
                        //DEPOSIT                        
                        pTM.TransferDtl.Add(new TransferModelDtl() {
                            TranID = 1,
                            DtlID = _tmpDtlCount,
                            wTranSeq = _tmpDtlCount,
                            wTransferTranType = TransferTranType.FROM,
                            wTransferType = TransferType.CASH,
                            RowID = 0,
                            wAgentCodeIn = __agent.wAgentCodeIn,
                            wType = "M",
                            wCompNo = pCompanyNo,
                            wAmount = pAmount,
                            wCurrCode = __company.wCurrCode,
                            wFxRate = _fxRate,
                            wFxRateToHKD = _fxRate,
                            wRefNo = "",
                            wRemark = "",
                            wSysRemark = _sysRemark,

                            CapitalDtl = new CapitalTranDtl() {
                                DtlID = _tmpDtlCount,
                                wBPlayRefNo = "",
                                wForeignRefNo = "",
                                wOperateRefNo = "",
                                wIOURefNo = "",
                                wIOUType = "",
                                wIOURid = 0,
                                //wCustomerRID = 0,
                                //wCustomerName = pCustomerName,
                                //wAmountHKD = pAmount * _fxRate,
                                wMType = ""
                            }
                        });
                        _tmpDtlCount++;
                        #endregion

                        #region Gen To Record
                        //DEPOSIT
                        pTM.TransferDtl.Add(new TransferModelDtl() {
                            TranID = 1,
                            DtlID = _tmpDtlCount,
                            wTranSeq = _tmpDtlCount,
                            wTransferTranType = TransferTranType.TO, //  CS ==Tran in(wTransferTranType = 'FROM' THEN 'CR' ELSE 'CS')
                            wTransferType = TransferType.CAPITAL,
                            RowID = 0,
                            wAgentCodeIn = __agent.wAgentCodeIn,
                            wType = "M",
                            wCompNo = pCompanyNo,
                            wAmount = pAmount,
                            wCurrCode = __company.wCurrCode,
                            wFxRate = _fxRate,
                            wFxRateToHKD = _fxRate,
                            wRefNo = "",
                            wRemark = "",
                            wSysRemark = _sysRemark,

                            CapitalDtl = new CapitalTranDtl() {
                                DtlID = _tmpDtlCount,
                                wBPlayRefNo = "",
                                wForeignRefNo = "",
                                wOperateRefNo = "",
                                wDayIssueInterest = (short)__adjOrgDate.Day,
                                wRate = pRate,
                                wMType = "",
                                wIOURefNo = "",
                                wIOUType = "",
                                wIOURid = 0
                            }
                        });
                        _tmpDtlCount++;
                        #endregion
                        pTCM.pTM = pTM;
                        pTCM.pTM.wMainCompNo = pCompanyNo;
                        pTCM.pTM.wCompNo = pCompanyNo;
                        pTCM.pTM.wUpdBy = __updatedBy;
                        pTCM.pTM.wAuthBy = __updatedBy;
                        pTCM.pTM.wAgentCodeIn = __agent.wAgentCodeIn;
                        bool _RtnResult = _tranUtil.Set_Transfer(ref pTCM);
                        if (_RtnResult) {
                            // Get New 月息單 record
                            _insertedTran = pTCM.TransferCentreResult.Where(q => q.wTransferTranType == TransferTranType.TO.ToString() && q.wTransferType == TransferType.CAPITAL.ToString() && q.wType == "M").FirstOrDefault();
                        }

                    }//end 加月息單
                    //Cancel月息單
                    else {
                        if (string.IsNullOrEmpty(pRefNo)) {
                            throw new Exception("RefNo can't be null");
                        }
                        string _msg = string.Empty;
                        GetCapitalTran_WebApiResult _tran = _webApiInfo.GetCapitalTran_WebApi(
                              new GetCapitalTran_WebApiRt() {
                                  pRefNo = pRefNo,
                                  pType = 'M',
                                  pStatus = 'O',
                                  pTranType = "CS",
                                  pCompLocationGrp = __company.wLocationGrp
                              }, ref _msg).FirstOrDefault();

                        if (_msg != "OK") {
                            throw new Exception("GetCapitalTran_WebApi Error:" + _msg);
                        }

                        if (_tran == null) {
                            throw new Exception("invalid RefNo");
                        }

                        var _dataLst = _webApiInfo.GetAgentChipsByCageWithCompNo(
                                         new GetAgentChipsByCageWithCompNoRt() {
                                             pAgentCodeIn = __agent.wAgentCodeIn,
                                             pCompNo = pCompanyNo,
                                             pCurrCode = __company.wCurrCode
                                         }, ref _msg).OrderByDescending(q => q.wCompNo == pCompanyNo).ThenBy(q => q.wCompNo);

                        if (_msg != "OK") {
                            throw new Exception("GetAgentChipsByCageWithCompNo Error:" + _msg);
                        }

                        if (_dataLst.Count() > 0) {
                            //var _compStore = _webApiInfo.GetAgent_CompStoreCard(
                            //           new GetAgent_CompStoreCardRt() {
                            //               pCompNo = pCompanyNo
                            //           }, ref _msg);

                            //if (_msg != "OK") {
                            //    throw new Exception("GetAgent_CompStoreCard Error:" + _msg);
                            //}
                            //RollsMary.Data.DataContext.ExpenseContext.GetCompCageListResult _compCage = new RollsMary.Data.DataContext.ExpenseContext.GetCompCageListResult() { wCageCodeIn = __cageCodeIn, wCompNo = pCompanyNo, wFullCName = __company.wCName };
                            //string _guid = DateTime.UtcNow.AddHours(8).ToString("yyyyMMddHHmmssfff");

                            int _tranId = 0;
                            int _tmpDtlCount = 0;
                            _fxRate = (decimal)_tran.wFxRate;   // 羅番月息單 的 currency
                            _sysRemark = "[提取月息單號碼 #" + pRefNo + " " + _tran.wCurrCode + " " + string.Format(ConstantString.STR_AMT_FORMAT_SMS, pAmount / 10000) + "萬]" + (pRemark != "" ? "\r\n" : "") + pRemark;

                            RollsMary.Web.Models.TransferCentreModel pTCM = new RollsMary.Web.Models.TransferCentreModel();
                            TransferModel pTM = new TransferModel();
                            pTM.wMainCompNo = pCompanyNo;
                            pTM.wCompNo = pCompanyNo;
                            pTM.wDepositor = pCustomerName;
                            pTM.wAgentCodeIn = __agent.wAgentCodeIn;
                            pTM.wCheckGuid = 'N';
                            pTM.wSMSRemark = _sysRemark;
                            pTM.wUpdBy = __updatedBy;
                            pTM.TransferDtl = new System.Collections.Generic.List<TransferModelDtl>();

                            #region Gen FROM Record
                            //WITHDRAWAL
                            _tranId++;
                            _tmpDtlCount++;
                            pTM.TransferDtl.Add(new TransferModelDtl() {
                                TranID = _tranId,
                                DtlID = _tmpDtlCount,
                                wTranSeq = _tmpDtlCount,
                                wTransferTranType = TransferTranType.FROM, //  CR = Tran out (wTransferTranType = 'FROM' THEN 'CR' ELSE 'CS')
                                wTransferType = TransferType.CAPITAL,
                                RowID = 0,
                                wAgentCodeIn = __agent.wAgentCodeIn,
                                wType = "M",
                                wCompNo = _tran.wCompNo,
                                wAmount = pAmount,
                                wCurrCode = _tran.wCurrCode,
                                wFxRate = _fxRate,
                                wFxRateToHKD = _fxRate,
                                wRefNo = pRefNo,
                                wRemark = "",
                                wSysRemark = _sysRemark,
                                //
                                CapitalDtl = new CapitalTranDtl() {
                                    DtlID = _tmpDtlCount,
                                    wDayIssueInterest = 0,
                                    wRate = 0,
                                    wIOURid = 0,
                                    wTtlAmt = _tran.wAmount
                                }
                            });
                            //end WITHDRAWAL
                            #endregion

                            //存卡 Process (out 月息單, in 存卡 再 out 存卡 [for 記錄, if out from other company, company transfer will process at TransferCentre])                            
                            #region Gen To Record
                            // 存卡 In or Transfer
                            _tmpDtlCount++;
                            pTM.TransferDtl.Add(new TransferModelDtl() {
                                TranID = _tranId,
                                DtlID = _tmpDtlCount,
                                wTranSeq = _tmpDtlCount,
                                wTransferTranType = TransferTranType.TO,
                                wTransferType = TransferType.CHIP,
                                RowID = 0,
                                wAgentCodeIn = __agent.wAgentCodeIn,
                                wType = "B",
                                wCompNo = pCompanyNo,
                                wAmount = pAmount,
                                wCurrCode = _tran.wCurrCode,
                                wFxRate = _fxRate,
                                wFxRateToHKD = _fxRate,
                                wRefNo = "",
                                wRemark = "",
                                wSysRemark = _sysRemark,
                                //
                                ChipDtl = new ChipTranDtl() {
                                    DtlID = _tmpDtlCount,
                                    wStoreType = "STORE_C",
                                    wTtlAmt = 0
                                }
                            });
                            // 存卡 Out
                            _tranId++;
                            _tmpDtlCount++;
                            pTM.TransferDtl.Add(new TransferModelDtl() {
                                TranID = _tranId,
                                DtlID = _tmpDtlCount,
                                wTranSeq = _tmpDtlCount,
                                wTransferTranType = TransferTranType.FROM,
                                wTransferType = TransferType.CHIP,
                                RowID = 0,
                                wAgentCodeIn = __agent.wAgentCodeIn,
                                wType = "B",
                                wCompNo = pCompanyNo,
                                wAmount = pAmount,
                                wCurrCode = _tran.wCurrCode,
                                wFxRate = _fxRate,
                                wFxRateToHKD = _fxRate,
                                wRefNo = "",
                                wRemark = "",
                                wSysRemark = _sysRemark,
                                //
                                ChipDtl = new ChipTranDtl() {
                                    DtlID = _tmpDtlCount,
                                    wStoreType = "STORE_C",
                                    wTtlAmt = 0
                                }
                            });
                            // To Cash
                            _tmpDtlCount++;
                            pTM.TransferDtl.Add(new TransferModelDtl() {
                                TranID = _tranId,
                                DtlID = _tmpDtlCount,
                                wTranSeq = _tmpDtlCount,
                                wTransferTranType = TransferTranType.TO,
                                wTransferType = TransferType.CASH,
                                RowID = 0,
                                wAgentCodeIn = __agent.wAgentCodeIn,
                                wType = "B",
                                wCompNo = pCompanyNo,
                                wAmount = pAmount,
                                wCurrCode = _tran.wCurrCode,
                                wFxRate = _fxRate,
                                wFxRateToHKD = _fxRate,
                                wRefNo = "",
                                wRemark = "",
                                wSysRemark = _sysRemark,
                                //
                                ChipDtl = new ChipTranDtl() {
                                    DtlID = _tmpDtlCount,
                                    wStoreType = "STORE_C",
                                    wTtlAmt = 0
                                }
                            });
                            #endregion

                            pTCM.pTM = pTM;
                            pTCM.pTM.wMainCompNo = pCompanyNo;
                            pTCM.pTM.wCompNo = pCompanyNo;
                            pTCM.pTM.wUpdBy = __updatedBy;
                            pTCM.pTM.wAuthBy = __updatedBy;
                            pTCM.pTM.wAgentCodeIn = __agent.wAgentCodeIn;
                            bool _RtnResult = _tranUtil.Set_Transfer(ref pTCM);
                            if (_RtnResult) {
                                // Get New 月息單 record if partial Settle
                                _insertedTran = pTCM.TransferCentreResult.Where(q => q.wTransferTranType == TransferTranType.TO.ToString() && q.wTransferType == TransferType.CAPITAL.ToString() && q.wType == "M").FirstOrDefault();
                                // Get 月息單 Settle record if fully settle
                                //if (_insertedTran != null) {
                                //    _insertedTran = pTCM.TransferCentreResult.Where(q => q.wTransferTranType == TransferTranType.FROM.ToString() && q.wTransferType == TransferType.CAPITAL.ToString() && q.wType == "M").FirstOrDefault();
                                //}
                            }

                        }//end if(_dataLst.Count() > 0)

                    }//Cancel月息單

                }//end if pCompnoNo > 0 & ...
                else {
                    throw new Exception("Invalid CompanyNo./Amount/CustomerName");
                }

                if (__errCode == 0) {
                    __responseXml =
                        new XElement("result",
                                   new XElement("resultCode", 1),
                                   new XElement("msg", "Success"),
                                   new XElement("customerName", ""),
                                   new XElement("amount", 0),
                                   new XElement("refNo", ""),
                                   new XElement("orgDate", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd")),
                                   new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss.fff")),
                                   new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName));

                    // if new 月息單 exist
                    if (_insertedTran != null) {
                        GetCapitalTran_Base_ByRowIDResult _capitalTran = new GetCapitalTran_Base_ByRowIDResult();
                        _capitalTran = _webApiInfo.GetCapitalTran_Base_ByRowID(new Data.RequestModels.GetByRowIdRt() { RowID = (long)_insertedTran.RowID, bPageSize = int.MaxValue, bPageNum = 1 }, ref __errMsg).FirstOrDefault();
                        if (_capitalTran != null) {
                            __responseXml =
                                new XElement("result",
                                        new XElement("resultCode", 1),
                                        new XElement("msg", "Success"),
                                        new XElement("customerName", _capitalTran.wDepositor),
                                        new XElement("amount", _capitalTran.wAmount),
                                        new XElement("refNo", _capitalTran.wRefNo),
                                        new XElement("orgDate", _capitalTran.wAmount == 0 ? DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd") : _capitalTran.wOrgDate.ToString("yyyy-MM-dd")), //要轉為  wOrgDate
                                        new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss.fff")),
                                        new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName));
                        }
                    }
                }
            }//end try
            catch (Exception ex) {
                __errCode = 2;
                __errMsg = ex.Message;
            }
        }

        private void getEmployeeChipTran() {
            //try {

            //    if (pCompanyNo > 0 && pAmount > 0 && !string.IsNullOrEmpty(pCustomerName)) {

            //        long? _authByUserRID = 0;
            //        decimal? _fxRate = 0;
            //        string _chipTranToken = string.Empty;

            //        string _counter = "1";

            //        if (__company == null) {
            //            throw new Exception("Invild company no. please check");
            //        }

            //        _fxRate = __wcf.GetCurrRate(__company.wCurrCode);

            //        var _dataLst = __wcf.GetAgentChipsByCageWithCompNo(__agent.wAgentCodeIn, pCompanyNo, __company.wCurrCode).OrderByDescending(q => q.wCompNo == pCompanyNo).ThenBy(q => q.wCompNo);

            //        if (_dataLst.Count() > 0) {

            //            decimal _remain = Convert.ToDecimal(pAmount);
            //            foreach (spqGetAgentChipsByCageResult _data in _dataLst) {
            //                if (_remain > _data.wBAmount) {
            //                    _data.wWithdrawAmt = _data.wBAmount;
            //                }
            //                else {
            //                    _data.wWithdrawAmt = _remain;
            //                }

            //                _remain = _remain - (_data.wWithdrawAmt ?? 0);
            //            }

            //            if (_remain > 0) {
            //                foreach (spqGetAgentChipsByCageResult _data in _dataLst) {
            //                    if (_remain > _data.wBAmountBindMax) {
            //                        _data.wWithdrawAmt = (_data.wWithdrawAmt ?? 0) + _data.wBAmountBindMax;
            //                    }
            //                    else {
            //                        _data.wWithdrawAmt = (_data.wWithdrawAmt ?? 0) + _remain;
            //                    }

            //                    _remain = pAmount - (_dataLst.Sum(q => q.wWithdrawAmt) ?? 0);
            //                    if (_remain <= 0)
            //                        break;
            //                }
            //            }

            //            if (_remain > 0) {
            //                throw new Exception("OVER_WITHDRAW");
            //            }

            //            var __submitChipLst = new List<vwChipTran>();
            //            var _compStore = __wcf.GetMAgentCompanyStoreCard();

            //            spqGetCompCageListResult _compCage = new spqGetCompCageListResult() { wCageCodeIn = __cageCodeIn, wCompNo = pCompanyNo, wFullCName = __company.wCName };

            //            string _guid = DateTime.UtcNow.AddHours(8).ToString("yyyyMMddHHmmssfff");

            //            //Withdraw From Other Companies
            //            List<spqGetAgentChipsByCageResult> _compTransferOut = _dataLst.Where(q => q.wCompNo != _compCage.wCompNo && RoundRight(q.wWithdrawAmt, 2) > 0).ToList();

            //            foreach (spqGetAgentChipsByCageResult _compAmt in _compTransferOut) {
            //                vwChipTran _agentOutData = new vwChipTran() {
            //                    RowID = __submitChipLst.Count,
            //                    wCompNo = _compAmt.wCompNo,
            //                    wCageCodeIn = _compAmt.wCageCodeIn,
            //                    wAgentCodeIn = _compAmt.wAgentCodeIn, //AGENT
            //                    wDepositor = pCustomerName,
            //                    wTranType = "CR",
            //                    wType = "B",
            //                    wCurrCode = __company.wCurrCode,
            //                    wFxRate = _fxRate,
            //                    wCashChip = _compAmt.wWithdrawAmt ?? 0,
            //                    wNNChip = 0,
            //                    wChipCode = "HKD",
            //                    wStatus = "O",
            //                    wGuid = _guid,
            //                    wIsInterest = "N",
            //                    wIsInternal = "Y",
            //                    wIsTransfer = "N",
            //                    wRemark = pRemark + string.Format(Lang.ChipTransferRemarkOut, _compCage.wFullCName),

            //                    wPeriodCodeIn = __periodCodeIn,
            //                    wDate = __wcf.GetECompShiftDateByCompAndDateTime(pCompanyNo, __curDateTimeLastSecond),
            //                    wShift = __inputShift,
            //                    wCounter = _counter,
            //                    wCurDateTime = __curDateTimeLastSecond,
            //                    wOrgDate = __curDateTimeLastSecond,
            //                    wAuthBy = _authByUserRID,
            //                    wUpdBy = __updatedBy,
            //                    wUpdDt = __curDateTimeLastSecond,
            //                    wLineGrp = _compAmt.wLineGrp,
            //                    wToken = _chipTranToken
            //                };

            //                __submitChipLst.Add(_agentOutData);
            //                vwChipTran _compOutData = new vwChipTran() {
            //                    RowID = __submitChipLst.Count,
            //                    wCompNo = _compAmt.wCompNo,
            //                    wCageCodeIn = _compAmt.wCageCodeIn,
            //                    wAgentCodeIn = _compStore.SingleOrDefault(q => q.wCompNo == _compCage.wCompNo).wAgentCodeIn, //STOREC
            //                    wDepositor = "",
            //                    wTranType = "CS",
            //                    wType = "B",
            //                    wCurrCode = __company.wCurrCode,
            //                    wFxRate = _fxRate,
            //                    wCashChip = _compAmt.wWithdrawAmt ?? 0,
            //                    wNNChip = 0,
            //                    wChipCode = "HKD",
            //                    wStatus = "O",
            //                    wGuid = _guid,
            //                    wIsInterest = "N",
            //                    wIsInternal = "N",
            //                    wIsTransfer = "N",
            //                    wRemark = pRemark + " " + string.Format(Lang.ChipTransferRemarkIn, _compAmt.wCompCName) + string.Format("({0} {1})", __agent.wAgentCode, __agent.wCName),

            //                    wPeriodCodeIn = __periodCodeIn,
            //                    wDate = __wcf.GetECompShiftDateByCompAndDateTime(pCompanyNo, __curDateTimeLastSecond),
            //                    wShift = __inputShift,
            //                    wCounter = _counter,
            //                    wCurDateTime = __curDateTimeLastSecond,
            //                    wOrgDate = __curDateTimeLastSecond,
            //                    wAuthBy = _authByUserRID,
            //                    wUpdBy = __updatedBy,
            //                    wUpdDt = __curDateTimeLastSecond,
            //                    wLineGrp = _compStore.SingleOrDefault(q => q.wCompNo == _compCage.wCompNo).wLineGrp
            //                };

            //                __submitChipLst.Add(_compOutData);
            //                vwChipTran _agentInData = new vwChipTran() {
            //                    RowID = __submitChipLst.Count,
            //                    wCompNo = _compCage.wCompNo,
            //                    wCageCodeIn = _compCage.wCageCodeIn,
            //                    wAgentCodeIn = __agent.wAgentCodeIn,
            //                    wDepositor = pCustomerName,
            //                    wTranType = "CS",
            //                    wType = "B",
            //                    wCurrCode = __company.wCurrCode,
            //                    wFxRate = _fxRate,
            //                    wCashChip = _compAmt.wWithdrawAmt ?? 0,
            //                    wNNChip = 0,
            //                    wChipCode = "HKD",
            //                    wStatus = "O",
            //                    wGuid = _guid,
            //                    wIsInterest = "N",
            //                    wIsInternal = "Y",
            //                    wIsTransfer = "N",
            //                    wRemark = pRemark + string.Format(Lang.ChipTransferRemarkIn, _compAmt.wCompCName),

            //                    wPeriodCodeIn = __periodCodeIn,
            //                    wDate = __wcf.GetECompShiftDateByCompAndDateTime(pCompanyNo, __curDateTimeLastSecond),
            //                    wShift = __inputShift,
            //                    wCounter = _counter,
            //                    wCurDateTime = __curDateTimeLastSecond,
            //                    wOrgDate = __curDateTimeLastSecond,
            //                    wAuthBy = _authByUserRID,
            //                    wUpdBy = __updatedBy,
            //                    wUpdDt = __curDateTimeLastSecond,
            //                    wLineGrp = __agent.wLineGrp
            //                };

            //                __submitChipLst.Add(_agentInData);
            //                vwChipTran _compInData = new vwChipTran() {
            //                    RowID = __submitChipLst.Count,
            //                    wCompNo = _compCage.wCompNo,
            //                    wCageCodeIn = _compCage.wCageCodeIn,
            //                    wAgentCodeIn = _compAmt.wStoreCardCodeIn,
            //                    wDepositor = "",
            //                    wTranType = "CR",
            //                    wType = "B",
            //                    wCurrCode = __company.wCurrCode,
            //                    wFxRate = _fxRate,
            //                    wCashChip = _compAmt.wWithdrawAmt ?? 0,
            //                    wNNChip = 0,
            //                    wChipCode = "HKD",
            //                    wStatus = "O",
            //                    wGuid = _guid,
            //                    wIsInterest = "N",
            //                    wIsInternal = "N",
            //                    wIsTransfer = "N",
            //                    wRemark = pRemark + string.Format(Lang.ChipTransferRemarkOut, _compCage.wFullCName) + string.Format("({0} {1})", __agent.wAgentCode, __agent.wCName),

            //                    wPeriodCodeIn = __periodCodeIn,
            //                    wDate = __wcf.GetECompShiftDateByCompAndDateTime(pCompanyNo, __curDateTimeLastSecond),
            //                    wShift = __inputShift,
            //                    wCounter = _counter,
            //                    wCurDateTime = __curDateTimeLastSecond,
            //                    wOrgDate = __curDateTimeLastSecond,
            //                    wAuthBy = _authByUserRID,
            //                    wUpdBy = __updatedBy,
            //                    wUpdDt = __curDateTimeLastSecond,
            //                    wLineGrp = _compAmt.wLineGrp
            //                };

            //                __submitChipLst.Add(_compInData);
            //            }

            //            //Cash Out
            //            vwChipTran _agentCashOutData = new vwChipTran() {
            //                RowID = __submitChipLst.Count,
            //                wCompNo = _compCage.wCompNo,
            //                wCageCodeIn = _compCage.wCageCodeIn,
            //                wAgentCodeIn = __agent.wAgentCodeIn,
            //                wDepositor = pCustomerName,
            //                wTranType = "CR",
            //                wType = "B",
            //                wCurrCode = __company.wCurrCode,
            //                wFxRate = _fxRate,
            //                wCashChip = pAmount,
            //                wNNChip = 0,
            //                wChipCode = "HKD",
            //                wStatus = "O",
            //                wGuid = _guid,
            //                wIsInterest = "N",
            //                wIsInternal = "N",
            //                wIsTransfer = "N",
            //                wRemark = pRemark,

            //                wPeriodCodeIn = __periodCodeIn,
            //                wDate = __wcf.GetECompShiftDateByCompAndDateTime(pCompanyNo, __curDateTime),
            //                wShift = __inputShift,
            //                wCounter = _counter,
            //                wCurDateTime = __curDateTime,
            //                wOrgDate = __curDateTime,
            //                wAuthBy = _authByUserRID,
            //                wUpdBy = __updatedBy,
            //                wUpdDt = __curDateTime,
            //                wLineGrp = __agent.wLineGrp,
            //                wToken = _chipTranToken
            //            };
            //            __submitChipLst.Add(_agentCashOutData);

            //            __wcf.ActionChipMovementCentre(__company.wCompNo, __company.wCompNo, __cageCodeIn, __agent.wLineGrp, __submitChipLst,
            //                            new List<vwCapitalTran>(), new List<vwIOUTran>(), new List<vwSpecialIOUTran>(), new List<vwIOUPenalty>(), new List<vwMonthlyInterest>());
            //        }
            //    }
            //    else {
            //        throw new Exception("Invalid CompanyNo./Amount/CustomerName");
            //    }

            //    if (__errCode == 0) {
            //        __responseXml =
            //            new XElement("result",
            //                        new XElement("resultCode", 1),
            //                        new XElement("msg", "Success"),
            //                        new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)));
            //    }
            //}
            //catch (Exception ex) {
            //    __errCode = 2;
            //    __errMsg = ex.Message;
            //}
        }

        private void getMonthlyInterestList() {
            try {
                string[] _statusArray = { "A", "S", "T", "I" };      //A = 尚未派息   S = 已派息	T = 只顯示取消派息 I =只顯示尚未派息及已派息           
                if (!(_statusArray.Any(pStatus.ToString().ToUpper().Contains)) || pStatus.ToString().Length != 1)
                    throw new Exception("Invalid Status parameter");


                List<GetMonthlyInterestWorkListResult> _result =
                    _webApiInfo.GetMonthlyInterestWorkList(new GetMonthlyInterestWorkListRt() { pCompNo = 0, pLocationGrp = "mac01", pDate = pInterestDate, pStatus = pStatus, pAction = "N", pLineGrp = "", bPageSize = int.MaxValue, bPageNum = 1 }, ref __errMsg);

                if (_result.Count == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("resultCode", __errCode),
                                    new XElement("msg", "No Record"),
                                    new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                    new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName)
                                    );
                } else {
                    if (__errCode == 0) {

                        __responseXml = new XElement("result",
                        new XElement("resultCode", 1),
                        new XElement("msg", "Success"),
                        new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                        new XElement("count", _result.Count),
                        from p in _result
                        select new XElement("data",
                                new XElement("agentName", p.wAgentCode_Display),
                                new XElement("agentCode", p.wAgentCName),
                                new XElement("currCode", p.wCurrCode),
                                new XElement("customerName", p.wCustCName),
                                new XElement("companyName", p.wCompName),
                                new XElement("refNo", p.wRefNo),
                                new XElement("orgDate", ((DateTime)p.wOrgDate).ToString(ConstantString.STR_DATE)),
                                new XElement("interestDate", ((DateTime)p.wInterestDate).ToString(ConstantString.STR_DATE)),
                                new XElement("capitalAmount", p.wCapitalAmount),
                                new XElement("rate", p.wRate),
                                new XElement("interestAmount", p.wConfrimInterestAmount),
                                new XElement("remark", p.wRemark),
                                new XElement("status", p.wStatus == "S" ? Lang.wStatus_S_InterestDist : p.wStatus == "A" ? Lang.wStatusA_NoInterest : Lang.wStatus_T_InterestCancel),
                                new XElement("updBy", p.wUpdByCName == null ? "" : p.wUpdByCName),
                                new XElement("updDate", p.wUpdDt == null ? "" : ((DateTime)p.wUpdDt).ToString(ConstantString.STR_DATETIME_LONG)),
                                   new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName)
                                ));
                    }
                }
            } catch (Exception ex) {
                __errCode = 2;
                __errMsg = ex.Message;
            }
        }

        private void getMonthlyInterestProcess(string pAction) {
            try {
                //A = 尚未派息   S = 已派息	T = 只顯示取消派息 I =只顯示尚未派息及已派息 

                __DebutAgentCodeIn = _webApiInfo.GetSysTable_ByItemCode(new GetSysTable_ByItemCodeRt() { pItemCode = "MI_SYSDEBUCTACC" }, ref __errMsg).FirstOrDefault().wValue;
                __DebutAgentCName = _webApiInfo.GetAgentByCodeIn(__DebutAgentCodeIn).FirstOrDefault().wCName;

                __guid = DateTime.UtcNow.AddHours(8).ToString("yyyyMMddHHmmssfff");
                __changeset = new List<GetMonthlyInterestResult>();
                string _sStatus = "S";
                List<GetMonthlyInterestWorkListResult> _result =
                    _webApiInfo.GetMonthlyInterestWorkList(new GetMonthlyInterestWorkListRt() { pCompNo = 0, pLocationGrp = "mac01", pDate = pInterestDate, pStatus = pAction, pAction = "N", pLineGrp = "", bPageSize = int.MaxValue, bPageNum = 1 }, ref __errMsg);
                if (pAction == "S") {
                    //if (pRefNo =="" )
                    //   throw new Exception("Invalid Ref. No.");

                    _result = _result.Where(q => q.wRefNo == pRefNo || pRefNo == "").ToList();
                    _sStatus = "T";
                }

                foreach (GetMonthlyInterestWorkListResult _spqGetMonthlylst in _result) {
                    GetMonthlyInterestResult _data = new GetMonthlyInterestResult();
                    _data.wCurrCode = _spqGetMonthlylst.wCurrCode;
                    _data.RowID = _spqGetMonthlylst.RowID.HasValue ? _spqGetMonthlylst.RowID.Value : long.MinValue;
                    _data.wAgentCodeIn = _spqGetMonthlylst.wAgentCodeIn;
                    _data.wCageCodeIn = __cageCodeIn;
                    _data.wCapitalAmount = _spqGetMonthlylst.wCapitalAmount.HasValue ? _spqGetMonthlylst.wCapitalAmount.Value : 0;
                    _data.wCapitalTranRid = _spqGetMonthlylst.wCapitalTranRID.HasValue ? _spqGetMonthlylst.wCapitalTranRID.Value : 0;
                    _data.wChargePenalty = _spqGetMonthlylst.wChargePenalty.HasValue ? _spqGetMonthlylst.wChargePenalty.Value : 0;
                    _data.wCompNo = __company.wCompNo;
                    _data.wConfrimInterestAmount = _spqGetMonthlylst.wConfrimInterestAmount.HasValue ? _spqGetMonthlylst.wConfrimInterestAmount.Value : 0;
                    _data.wConfrimPenalty = _spqGetMonthlylst.wConfrimPenalty.HasValue ? _spqGetMonthlylst.wConfrimPenalty.Value : 0;
                    _data.wCrtBy = __updatedBy;
                    _data.wCurDateTime = DateTime.UtcNow.AddHours(8);
                    _data.wInterestAmount = _spqGetMonthlylst.wInterestAmount.HasValue ? _spqGetMonthlylst.wInterestAmount.Value : 0;
                    _data.wInterestDate = _spqGetMonthlylst.wInterestDate.HasValue ? _spqGetMonthlylst.wInterestDate.Value : DateTime.MinValue;
                    _data.wPeriodCodeIn = __periodCodeIn;
                    _data.wRealInterestAmount = _spqGetMonthlylst.wRealInterestAmount.HasValue ? _spqGetMonthlylst.wRealInterestAmount.Value : 0;
                    _data.wRealPenalty = _spqGetMonthlylst.wRealPenalty.HasValue ? _spqGetMonthlylst.wRealPenalty.Value : 0;
                    _data.wRefNo = _spqGetMonthlylst.wRefNo;
                    _data.wRemark = _spqGetMonthlylst.wRemark;
                    _data.wShift = __inputShift[0];
                    _data.wStatus = _sStatus[0];
                    _data.wTtlPenalty = _spqGetMonthlylst.wTtlPenalty.HasValue ? _spqGetMonthlylst.wTtlPenalty.Value : 0;
                    _data.wUpdBy = __updatedBy;
                    _data.wUpdDt = DateTime.UtcNow.AddHours(8);
                    _data.wDepositDateTime = _spqGetMonthlylst.wOrgDate.HasValue ? _spqGetMonthlylst.wOrgDate.Value : DateTime.MinValue;
                    _data.wCustomerRid = _spqGetMonthlylst.wCustomerRid;
                    _data.wAgentCName = _spqGetMonthlylst.wAgentCName;
                    _data.wAgentCode_Display = _spqGetMonthlylst.wAgentCode_Display;
                    _data.wRate = _spqGetMonthlylst.wRate;
                    _data.wPenaltyID = _spqGetMonthlylst.wPenaltyID;
                    _data.wTtlCapitalAmount = 0;
                    _data.wTtlRolling = 0;
                    _data.wYearMth = (_spqGetMonthlylst.wInterestDate.HasValue ? _spqGetMonthlylst.wInterestDate.Value : DateTime.MinValue).ToString("yyyy") + (_spqGetMonthlylst.wInterestDate.HasValue ? _spqGetMonthlylst.wInterestDate.Value : DateTime.MinValue).ToString("MM");
                    _data.wPoint = 0;
                    _data.wIsPartialPoint = 'N';
                    __changeset.Add(_data);
                }

                __totalCount = __changeset.Count();
                //vwMonthlyInterest _rtn;
                for (int _row = 0; _row < __totalCount; _row++) {
                    _webApiInfo.SetProcessMonthlyInterest(new SetProcessMonthlyInterestRt() {
                        pCageCodeIn = __cageCodeIn,
                        pCompNo = __company.wCompNo,
                        pInputDate = __inputDate,
                        pInputShift = __inputShift,
                        pPeriodCodeIn = __periodCodeIn,
                        pCounter = "1",
                        pLineGrp = __userLineGrp,
                        pIsMonthlySendInterest = __isMonthlySendInterest,
                        bActionType = 'U',
                        bMainCompNo = pCompanyNo,
                        pData = new List<GetMonthlyInterestResult>() { __changeset[_row] }
                    }, ref __errCode, ref __errMsg);
                    //_rtn = __wcf.InvokeUpdatevwMonthlyInterest(__changeset[_row]);
                    if (__errCode != 0)
                        throw new Exception("Error in MonthlyInterestProcess " + __errMsg + ", try again");

                    //if (__errCode != 0)
                    //    throw new Exception("Error in vwChipTran Add, try again");
                }
                if (__totalCount == 0) {
                    __responseXml =
                       new XElement("result",
                                   new XElement("resultCode", 0),
                                   new XElement("msg", "No record to Add/Update"),
                                   new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                   new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName));

                } else if (__errCode == 0) {
                    __responseXml =
                        new XElement("result",
                                    new XElement("resultCode", 1),
                                    new XElement("msg", "Success"),
                                    new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                    new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName));
                }
            } catch (Exception ex) {
                __errCode = 2;
                __errMsg = ex.Message;
            }
        }

        private void InvokeInsertRecords(object _rtnRecord) {
            //try {
            //    __submitChipLst = new List<vwChipTran>();
            //    List<vwMonthlyInterest> _submitMonthlyInterest = new List<vwMonthlyInterest>();
            //    __submitIOUPenaltyLst = new List<vwIOUPenalty>();
            //    _submitMonthlyInterest.Add(_rtnRecord);
            //    DateTime _curDateTime = DateTime.UtcNow.AddHours(8);
            //    DateTime _curDateTimeLastSecond = DateTime.UtcNow.AddHours(8).AddSeconds(-1);
            //    spqGetCompCageListResult _compCage = new spqGetCompCageListResult() { wCageCodeIn = __cageCodeIn, wCompNo = __company.wCompNo, wFullCName = __company.wCName };
            //    string _remark = "";
            //    if (_rtnRecord.wStatus == "S") {
            //        vwChipTran _agentOutData = new vwChipTran() {
            //            RowID = __submitChipLst.Count,
            //            wCompNo = _rtnRecord.wCompNo,
            //            wCageCodeIn = _rtnRecord.wCageCodeIn,
            //            wAgentCodeIn = __DebutAgentCodeIn,  // Now HardCode星1 SavedRecord.wAgentCodeIn, //AGENT
            //            wDepositor = __DebutAgentCName,
            //            //wCustomerRowID = SavedRecord.wCustomerRid,
            //            wTranType = "CR",
            //            wType = "B",
            //            wCurrCode = _rtnRecord.wCurrCode,
            //            wCashChip = _rtnRecord.wConfrimInterestAmount + _rtnRecord.wConfrimPenalty,
            //            wNNChip = 0,
            //            wChipCode = "HKD",
            //            wMonthlyRowID = _rtnRecord.RowID,
            //            wStatus = "O",
            //            wGuid = __guid,
            //            wIsInterest = "N",
            //            wIsInternal = "N",
            //            wIsTransfer = "N",
            //            wRemark = _rtnRecord.wRemark + Environment.NewLine + "[" + _rtnRecord.wInterestDate.ToString("yyyy") + Lang.year + _rtnRecord.wInterestDate.ToString("MM") + Lang.month + ", " + _rtnRecord.wAgentCode_Display + " " + _rtnRecord.wAgentCName + " " + Lang.txtCapitalM + _rtnRecord.wRefNo + Lang.wPayment + Lang.CreditTypeMonRate + (_rtnRecord.wInterestAmount / Convert.ToDecimal(AcsUtils.AmtBase())).ToString("#,##0.####") + Lang.tenk + "(" + Lang.wInterestRate + _rtnRecord.wRate.Value.ToString("#,##0.####") + "%)" + ", " + Lang.wDeduct + Lang.txtPenalty + (_rtnRecord.wConfrimPenalty / Convert.ToDecimal(AcsUtils.AmtBase())).ToString("#,##0.####") + Lang.tenk + ", " + Lang.wReal + (_rtnRecord.wConfrimInterestAmount / Convert.ToDecimal(AcsUtils.AmtBase())).ToString("#,##0.####") + Lang.tenk + (!__isMonthlySendInterest ? ", " + Lang.txtPoint + (_rtnRecord.wPoint ?? 0).ToString("#,##0.####") : "") + "]",
            //            wPeriodCodeIn = __periodCodeIn,
            //            wDate = __inputDate ?? _curDateTimeLastSecond,
            //            wShift = __inputShift,
            //            wCounter = "1",
            //            wCurDateTime = _curDateTimeLastSecond,
            //            wOrgDate = _curDateTimeLastSecond,
            //            wAuthBy = _rtnRecord.wUpdBy,
            //            wUpdBy = _rtnRecord.wUpdBy,
            //            wUpdDt = _curDateTimeLastSecond,
            //            wLineGrp = __userLineGrp
            //        };

            //        __submitChipLst.Add(_agentOutData);


            //        //存卡 IN數
            //        vwChipTran _agentInData = new vwChipTran() {
            //            RowID = __submitChipLst.Count,
            //            wCompNo = _compCage.wCompNo,
            //            wCageCodeIn = _compCage.wCageCodeIn,
            //            wAgentCodeIn = _rtnRecord.wAgentCodeIn,
            //            wDepositor = _rtnRecord.wAgentCName,
            //            //wCustomerRowID = SavedRecord.wCustomerRid,
            //            wTranType = "CS",
            //            wType = "B",
            //            wCurrCode = _rtnRecord.wCurrCode,
            //            wCashChip = _rtnRecord.wConfrimInterestAmount,
            //            wNNChip = 0,
            //            wChipCode = "HKD",
            //            wMonthlyRowID = _rtnRecord.RowID,
            //            wStatus = "O",
            //            wGuid = __guid,
            //            wIsInterest = "N",
            //            wIsInternal = "N",
            //            wIsTransfer = "N",
            //            wLinkRefNo = _rtnRecord.wRefNo,
            //            wRemark = _rtnRecord.wRemark + Environment.NewLine + "[" + _rtnRecord.wInterestDate.ToString("yyyy") + Lang.year + _rtnRecord.wInterestDate.ToString("MM") + Lang.month + ", " + Lang.txtCapitalM + _rtnRecord.wRefNo + Lang.wPayment + Lang.CreditTypeMonRate + (_rtnRecord.wInterestAmount / 10000).ToString("#,##0.####") + Lang.tenk + "(" + Lang.wInterestRate + _rtnRecord.wRate.Value.ToString("#,##0.####") + "%)" + ", " + Lang.wDeduct + Lang.txtPenalty + (_rtnRecord.wConfrimPenalty / Convert.ToDecimal(AcsUtils.AmtBase())).ToString("#,##0.####") + Lang.tenk + ", " + Lang.wReal + (_rtnRecord.wConfrimInterestAmount / Convert.ToDecimal(AcsUtils.AmtBase())).ToString("#,##0.####") + Lang.tenk + (!__isMonthlySendInterest ? ", " + Lang.txtPoint + (_rtnRecord.wPoint ?? 0).ToString("#,##0.####") : "") + "]",
            //            wPeriodCodeIn = __periodCodeIn,
            //            wDate = __inputDate ?? _curDateTimeLastSecond,
            //            wShift = __inputShift,
            //            wCounter = "1",
            //            wCurDateTime = _curDateTimeLastSecond,
            //            wOrgDate = _curDateTimeLastSecond,
            //            wAuthBy = _rtnRecord.wUpdBy,
            //            wUpdBy = _rtnRecord.wUpdBy,
            //            wUpdDt = _curDateTimeLastSecond,
            //            wLineGrp = __userLineGrp
            //        };

            //        __submitChipLst.Add(_agentInData);
            //        __transferTo = _agentInData;
            //        _remark = _agentInData.wRemark;

            //    }
            //    else {
            //        vwChipTran _agentOutData = new vwChipTran() {
            //            RowID = __submitChipLst.Count,
            //            wCompNo = _rtnRecord.wCompNo,
            //            wCageCodeIn = _rtnRecord.wCageCodeIn,
            //            wAgentCodeIn = __DebutAgentCodeIn,  // Now HardCode星1 SavedRecord.wAgentCodeIn, //AGENT
            //            wDepositor = __DebutAgentCName,
            //            //wCustomerRowID = SavedRecord.wCustomerRid,
            //            wTranType = "CS",
            //            wType = "B",
            //            wCashChip = _rtnRecord.wConfrimInterestAmount + _rtnRecord.wConfrimPenalty,
            //            wNNChip = 0,
            //            wChipCode = "HKD",
            //            wMonthlyRowID = _rtnRecord.RowID,
            //            wStatus = "O",
            //            wGuid = __guid,
            //            wIsInterest = "N",
            //            wIsInternal = "N",
            //            wIsTransfer = "N",
            //            wRemark = Lang.btnCancel + Lang.CreditTypeMonRate + " " + _rtnRecord.wRemark + Environment.NewLine + "[" + _rtnRecord.wInterestDate.ToString("yyyy") + Lang.year + _rtnRecord.wInterestDate.ToString("MM") + Lang.month + ", " + _rtnRecord.wAgentCode_Display + " " + _rtnRecord.wAgentCName + " " + Lang.txtCapitalM + _rtnRecord.wRefNo + Lang.wPayment + Lang.CreditTypeMonRate + (_rtnRecord.wInterestAmount / Convert.ToDecimal(AcsUtils.AmtBase())).ToString("#,##0.####") + Lang.tenk + "(" + Lang.wInterestRate + _rtnRecord.wRate.Value.ToString("#,##0.####") + "%)" + ", " + Lang.wDeduct + Lang.txtPenalty + (_rtnRecord.wConfrimPenalty / Convert.ToDecimal(AcsUtils.AmtBase())).ToString("#,##0.####") + Lang.tenk + ", " + Lang.wReal + (_rtnRecord.wConfrimInterestAmount / Convert.ToDecimal(AcsUtils.AmtBase())).ToString("#,##0.####") + Lang.tenk + (!__isMonthlySendInterest ? ", " + Lang.txtPoint + (_rtnRecord.wPoint ?? 0).ToString("#,##0.####") : "") + "]",
            //            wPeriodCodeIn = __periodCodeIn,
            //            wDate = __inputDate ?? _curDateTimeLastSecond,
            //            wShift = __inputShift,
            //            wCounter = "1",
            //            wCurDateTime = _curDateTimeLastSecond,
            //            wOrgDate = _curDateTimeLastSecond,
            //            wAuthBy = _rtnRecord.wUpdBy,
            //            wUpdBy = _rtnRecord.wUpdBy,
            //            wUpdDt = _curDateTimeLastSecond,
            //            wLineGrp = __userLineGrp,
            //            wCurrCode = _rtnRecord.wCurrCode
            //        };

            //        __submitChipLst.Add(_agentOutData);


            //        //存卡 IN數
            //        vwChipTran _agentInData = new vwChipTran() {
            //            RowID = __submitChipLst.Count,
            //            wCompNo = _compCage.wCompNo,
            //            wCageCodeIn = _compCage.wCageCodeIn,
            //            wAgentCodeIn = _rtnRecord.wAgentCodeIn,
            //            wDepositor = _rtnRecord.wAgentCName,
            //            //wCustomerRowID = SavedRecord.wCustomerRid,
            //            wTranType = "CR",
            //            wType = "B",
            //            wCurrCode = _rtnRecord.wCurrCode,
            //            wCashChip = _rtnRecord.wConfrimInterestAmount,
            //            wNNChip = 0,
            //            wChipCode = "HKD",
            //            wMonthlyRowID = _rtnRecord.RowID,
            //            wStatus = "O",
            //            wGuid = __guid,
            //            wIsInterest = "N",
            //            wIsInternal = "N",
            //            wIsTransfer = "N",
            //            wLinkRefNo = _rtnRecord.wRefNo,
            //            wRemark = Lang.btnCancel + Lang.CreditTypeMonRate + " " + _rtnRecord.wRemark + Environment.NewLine + "[" + _rtnRecord.wInterestDate.ToString("yyyy") + Lang.year + _rtnRecord.wInterestDate.ToString("MM") + Lang.month + ", " + Lang.txtCapitalM + _rtnRecord.wRefNo + Lang.wPayment + Lang.CreditTypeMonRate + (_rtnRecord.wInterestAmount / 10000).ToString("#,##0.####") + Lang.tenk + "(" + Lang.wInterestRate + _rtnRecord.wRate.Value.ToString("#,##0.####") + "%)" + ", " + Lang.wDeduct + Lang.txtPenalty + (_rtnRecord.wConfrimPenalty / Convert.ToDecimal(AcsUtils.AmtBase())).ToString("#,##0.####") + Lang.tenk + ", " + Lang.wReal + (_rtnRecord.wConfrimInterestAmount / Convert.ToDecimal(AcsUtils.AmtBase())).ToString("#,##0.####") + Lang.tenk + (!__isMonthlySendInterest ? ", " + Lang.txtPoint + (_rtnRecord.wPoint ?? 0).ToString("#,##0.####") : "") + "]",
            //            wPeriodCodeIn = __periodCodeIn,
            //            wDate = __inputDate ?? _curDateTimeLastSecond,
            //            wShift = __inputShift,
            //            wCounter = "1",
            //            wCurDateTime = _curDateTimeLastSecond,
            //            wOrgDate = _curDateTimeLastSecond,
            //            wAuthBy = _rtnRecord.wUpdBy,
            //            wUpdBy = _rtnRecord.wUpdBy,
            //            wUpdDt = _curDateTimeLastSecond,
            //            wLineGrp = __userLineGrp
            //        };

            //        __submitChipLst.Add(_agentInData);
            //        _remark = _agentInData.wRemark;
            //        __transferTo = _agentInData;


            //    }
            //    //--SAVE 存卡及　罰息
            //    if (__submitChipLst.Count > 0) {
            //        Wcf _wcf = new Wcf();
            //        _wcf.MonthlyInterestChipProcess((int)__company.wMapCompNo, __company.wCompNo, __cageCodeIn,
            //                                                                                        __userLineGrp, _remark, __submitChipLst,
            //                                                                                        __submitIOUPenaltyLst, _submitMonthlyInterest);

            //    }
            //}
            //catch (Exception ex) {
            //    __errCode = 2;
            //    __errMsg = ex.Message;
            //}
        }

        private void GetCheckActionAuthority() {
            try {
                GetCheckActionAuthorityRt _rt = new GetCheckActionAuthorityRt() {
                    pFunctionCd = pFunctionCode,
                    pActionType = pActionType,
                    pActionCode = pActionCode,
                    pCompNo = pCompanyNo,
                    pCageCodeIn = pCageCodeIn,
                    pMachineName = pMachineName,
                    pActionAgentCodeIn = pActionAgentCodeIn,
                    pLoginID = pLoginID
                };
                List<GetCheckActionAuthorityResult> _result = _webApiInfo.GetCheckActionAuthority(_rt, ref __errMsg);
                string _msg = string.Empty;
                if (__errMsg == "OK") {
                    if (_result.Count == 0) {
                        _msg = "No Record";
                        __responseXml =
                            new XElement("result",
                                        new XElement("resultCode", 0),
                                        new XElement("loginID", 0),
                                        new XElement("msg", _msg)
                                        );
                    } else {
                        switch (_result.Select(s => s.wResult).FirstOrDefault()) {
                            case 0:
                                _msg = "Success";
                                break;
                            case 1:
                                _msg = "Empty usr";
                                break;
                            case 2:
                                _msg = "Unauthorized";
                                break;
                            case 3:
                                _msg = "Expired";
                                break;
                            case 4:
                                _msg = "Expired ActionCode";
                                break;
                            case 5:
                                _msg = "Empty Right";
                                break;
                            case 6:
                                _msg = "ReLogin";
                                break;
                            case 7:
                                _msg = "Wrong Pw";
                                break;
                        };
                        __responseXml =
                            new XElement("result",
                                        new XElement("resultCode", _result.Select(s => s.wResult).FirstOrDefault() == 0 ? 1 : 0),
                                        new XElement("loginID", _result.Select(s => s.wUpdateUserRid).FirstOrDefault() ?? 0),
                                        new XElement("msg", _msg)
                                        );
                    }
                } else {
                    _msg = __errMsg;
                    __responseXml =
                        new XElement("result",
                                    new XElement("resultCode", 0),
                                    new XElement("loginID", 0),
                                    new XElement("msg", _msg)
                                    );
                }
            } catch (Exception ex) {
                __errCode = 2;
                __errMsg = ex.Message;
            }
        }

        #region Utils
        public static decimal RoundRight(decimal? NumberToRound, int DecimalPlaces) {
            decimal decTemp = Decimal.Round((NumberToRound ?? 0), DecimalPlaces);
            string strNumber = (NumberToRound ?? 0).ToString();
            if (strNumber.Contains(".")) {
                strNumber = strNumber.Split('.')[1];
                if (strNumber.Length > DecimalPlaces) {
                    strNumber = strNumber.Substring(DecimalPlaces, 1);
                    if (strNumber == "5") {
                        decimal decAddOn = (decimal)(5 / (decimal)(Math.Pow(10, DecimalPlaces + 1)));
                        decTemp = Decimal.Round((NumberToRound ?? 0) + decAddOn, DecimalPlaces);
                    }
                }
            }
            return decTemp;
        }

        #endregion
    }
}