using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Data.Infos;
using RollsMary.Data.Infos.WebApi;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Web.Helpers;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using System.Web;
using System.Xml.Linq;

namespace RollsMary.Web.Api_For_UO {
    public partial class KioskReport : System.Web.UI.Page {

        NameValueCollection __valCollect;
        WebApiInfo _webApiInfo = new WebApiInfo();
        public const string STR_DATETIME = "yyyy-MM-dd HH:mm:ss";
        public const string STR_DATE = "yyyy-MM-dd";

        XElement __responseXml = new XElement("Empty");

        string __systemId = string.Empty;
        string __licenseKey = string.Empty;
        string __apiName = string.Empty;
        string __agentCode = string.Empty;

        string __vipRoomId = string.Empty;

        int __errCode = 0;
        string __errMsg = string.Empty;

        int? _errCode_wcf = 0;
        string _errMsg_wcf = "";

        Int64 __rowID = 0;

        DateTime? __FDate = null;
        DateTime? __TDate = null;
        DateTime? __Date = null;

        string __showSubLevel = string.Empty;
        string __yearMth = string.Empty;
        string __compType = string.Empty;
        string __agentCodeIn = string.Empty;
        string __searchType = string.Empty;
        string __rtnCurr = string.Empty;
        string __locationGrp = string.Empty;

        // Properties 
        #region Properties

        //Wcf _wcf = new Wcf();
        #endregion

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

                    if (__valCollect["system_Id"] is string) __systemId = __valCollect["system_Id"].ToString();
                    if (__valCollect["license_Key"] is string) __licenseKey = __valCollect["license_Key"].ToString();
                    if (__valCollect["apiName"] is string) __apiName = __valCollect["apiName"].ToString();

                    if (__valCollect["rowID"] is string) Int64.TryParse(__valCollect["rowID"].ToString(), out __rowID);
                    if (__valCollect["pFDate"] is string) {
                        __FDate = (Utils.StringToDateTime(__valCollect["pFDate"].ToString()) == null) ? null : Utils.StringToDateTime(__valCollect["pFDate"].ToString());
                    }
                    if (__valCollect["pTDate"] is string) {
                        __TDate = (Utils.StringToDateTime(__valCollect["pTDate"].ToString()) == null) ? null : Utils.StringToDateTime(__valCollect["pTDate"].ToString());
                    }

                    if (__valCollect["pDate"] is string) {
                        __Date = (Utils.StringToDateTime(__valCollect["pDate"].ToString()) == null) ? null : Utils.StringToDateTime(__valCollect["pDate"].ToString());
                    }

                    if (__valCollect["pAgentCodeIn"] is string) __agentCodeIn = __valCollect["pAgentCodeIn"].ToString();
                    if (__valCollect["pShowSubLvlType"] is string) __showSubLevel = __valCollect["pShowSubLvlType"].ToString();  // "N" is 個人  "Y"  is 下線
                    if (__valCollect["pYearMth"] is string) __yearMth = __valCollect["pYearMth"].ToString();
                    if (__valCollect["pCompType"] is string) __compType = __valCollect["pCompType"].ToString();
                    if (__valCollect["pAgentCode"] is string) __agentCode = __valCollect["pAgentCode"].ToString();
                    if (__valCollect["pRtnCurr"] is string) __rtnCurr = __valCollect["pRtnCurr"].ToString();
                    if (__valCollect["pLocationGrp"] is string) __locationGrp = __valCollect["pLocationGrp"].ToString();


                    if (SysUtil.IsApiLicense_Ok(__systemId, __licenseKey)) {

                        switch (__apiName) {

                            #region GrpReport_Store
                            case "chipStore1": //存碼細報表 
                                               //查詢-->存碼狀況查詢-->tab存碼細/總數表->細數表
                                ExportAtRptChipStore1(__valCollect);
                                break;
                            #endregion

                            #region GrpReport_Rolling
                            // 轉碼報表 (rpt link) //"~/ExcelTemplate/AtRptRolling1Temp.xlsx")
                            case "rolling1":
                                ExportAtRptRolling1();
                                break;
                            case "rolling2": //轉碼細報表    --ok
                                             //查詢-->轉碼查詢-->tab轉碼查詢->列印轉碼細數表
                                ExportAtRptRollingDetails();
                                break;
                            #endregion

                            #region GrpReport_IOU
                            case "rMarkerReport":   //報表-->借貸表
                                                    //報表-->借貸表
                                ExportAtRptMarkerReport(__valCollect);
                                break;
                            // 借貸提存表 (rpt link)
                            case "rMarkerTran":  //~/ExcelTemplate/RptMarkerTran.xlsx")
                                ExportRptMarkerTran(__valCollect);
                                break;
                            #endregion

                            #region GrpReport_Expense
                            // 消費管理->報表
                            case "rExpenseTranKioskReport":
                                ExportRptExpenseTran();
                                break;
                            #endregion

                            #region GrpReport_MonthEnd
                            case "rSalarySummary": //碼佣糧單
                                ExportAtRptSalarySummary();
                                break;
                            #endregion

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

                    RollsMary.Data.Infos.Base.BaseInfo _baseInfo = new Data.Infos.Base.BaseInfo();

                    //Data.RequestModels.Base.WriteApiLogRt _log = new Data.RequestModels.Base.WriteApiLogRt() {
                    //    pCompNo = 99,
                    //    pSrc = "UOApps",
                    //    pPostData = _postData,
                    //    pTranType = "I",
                    //    pStatus = "O",
                    //    pApiName = __apiName,
                    //    pQueryStr = SysUtil.Decrpt_And_ConvertToString(Request.RawUrl, false),
                    //    pResponse = __responseXml.ToString(),
                    //};

                    ////__wcf.WriteApiLog(99, __apiName, SysUtil.Decrpt_And_ConvertToString(Request.RawUrl, false), _postData, "I", "UOApps", __responseXml.ToString(), null);
                    //_baseInfo.WriteApiLog(_log, ref _errCode_wcf, ref _errMsg_wcf);

                    //Log
                    _logUtil.LogApi("API_UO_Other", "KioskReport", __apiName, __startCallDate, __valCollect, __responseXml);
                    Response.Write(__responseXml.ToString());
                } catch (Exception ex) {
                    string _responseStr = "[Err]" + ex.Message + "\r\n" + ex.StackTrace + "\r\n";
                    Response.Write(string.Format("{0}\t{1}\r\n{2}\r\n\r\n", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME), "", _responseStr));
                    _logUtil.LogApi("API_UO_Other", "KioskReport", __apiName, __startCallDate, __valCollect, string.Empty, ex);
                }
            }
        }


        //存碼細報表 
        private void ExportAtRptChipStore1(NameValueCollection __valCollect) {


            string _TAgent = "";
            int __pxCompNo = 0;
            string __pxCageCodeIn = "";

            if (__valCollect["pSearchType"] is string) __searchType = __valCollect["pSearchType"].ToString(); //B is 存卡 I is 存單

            if (string.IsNullOrEmpty(__searchType) || string.IsNullOrEmpty(__agentCodeIn)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                string _startDate = (__FDate == null) ? "" : ((DateTime)__FDate).ToString(STR_DATETIME);
                string _endDate = (__TDate == null) ? "" : ((DateTime)__TDate).ToString(STR_DATETIME);


                if (__TDate == null) {
                    _endDate = DateTime.UtcNow.AddHours(8).Date.AddHours(23).AddMinutes(59).AddSeconds(59).ToString(STR_DATETIME);
                }

                __agentCode = (_webApiInfo.GetAgentByCodeIn(__agentCodeIn).FirstOrDefault()).wAgentCode;

                string strExtend = "";
                strExtend = string.Format("pReport={0}&pCompNo={1}&pCageCodeIn={2}&pAgentCodeIn={3}&pTAgentCode={4}&pFDate={5}&pTDate={6}&pType={7}&pSearchType={8}&pLineGrp={9}&" +
                                          "pCompanies={10}&pVoucherNo={11}&pIsInternal={12}&pKioskType={13}",
                                   "CHIPSTORE1RPT", __pxCompNo.ToString(), __pxCageCodeIn, __agentCodeIn, _TAgent, _startDate,
                                   _endDate, "DTL", __searchType, "", "", "", "N", "Y");

                ToGenAccessToken(strExtend);
            }
        }

        //轉碼報表
        private void ExportAtRptRolling1() {

            if (string.IsNullOrEmpty(__showSubLevel) || __yearMth.Length != 6 || string.IsNullOrEmpty(__compType) || string.IsNullOrEmpty(__agentCodeIn)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {

                string _agentLevel = "";
                string _agentCode = "";
                string _agentCName = "";
                string _includeOthLineGrp = "N";

                string _agentSubLevelCName = "";
                decimal _amt = 0;
                string _startDate = (__FDate == null) ? "" : ((DateTime)__FDate).ToString(STR_DATETIME);
                string _endDate = (__TDate == null) ? "" : ((DateTime)__TDate).ToString(STR_DATETIME);

                //  string _showSubLevel = "N"; // "N" is 個人  "Y"  is 下線
                string _selectedCompany = "";
                string _showLineGrp = "";
                string _groupByCardCode = "N";
                string _lineGrp = "";
                __rtnCurr = string.IsNullOrEmpty(__rtnCurr) ? "HKD" : __rtnCurr;
                __locationGrp = string.IsNullOrEmpty(__locationGrp) ? "mac01" : __locationGrp;


                if (__compType == "0") {
                    _selectedCompany = string.Join(",", StaticSysInfo.mCompany.Where(q => q.wStatus == 'A' && q.wNotForRolling == 0).Select(q => q.wCompNo).ToArray<int>()).ToString();
                    //int[] _compArr = _wcf.GetMCompany().Where(q => q.wStatus == "A" && q.wNotForRolling == 0).Select(q => q.wCompNo).ToArray<int>();
                    if (_selectedCompany == "") _selectedCompany = null;
                } else {
                    int pCompNo = int.Parse(__compType);
                    _selectedCompany = string.Join(",", StaticSysInfo.mCompany.Where(q => q.wStatus == 'A' && q.wNotForRolling == 0 && q.wCompNo == pCompNo).Select(q => q.wCompNo).ToArray<int>());
                    if (_selectedCompany == "") _selectedCompany = null;
                }

                GetAgentByCodeInResult _agent = _webApiInfo.GetAgentByCodeIn(__agentCodeIn).FirstOrDefault();
                _agentCode = _agent.wAgentCode;
                _agentCName = _agent.wCName;
                string strExtend = "";
                strExtend = string.Format("pReport={0}&pAgentLevel={1}&pAgentCodeIn={2}&pSelectedCompany={3}&pShowSubLevel={4}&pFDate={5}&pTDate={6}&pYearMth={7}&pAmt={8}&pLineGrp={9}&" +
                                          "pAgentCName={10}&pAgentSubLevelCName={11}&pAgentCode={12}&pIncludeOthLineGrp={13}&pShowLineGrp={14}&pGroupByCardCode={15}&pKioskType={16}&" +
                                          "pRtnCur={17}&pLocationGrp={18}",
                                          "ROLLING1RPT", _agentLevel, __agentCodeIn, _selectedCompany, __showSubLevel, _startDate,
                                          _endDate, __yearMth, Convert.ToString(_amt),
                                          _lineGrp, _agentCName, _agentSubLevelCName, _agentCode, _includeOthLineGrp, _showLineGrp, _groupByCardCode, "Y", __rtnCurr, __locationGrp);
                ToGenAccessToken_Excel(strExtend);
            }

        }

        //轉碼細報表
        private void ExportAtRptRollingDetails() {

            if (string.IsNullOrEmpty(__agentCodeIn) || string.IsNullOrEmpty(__compType) || __yearMth.Length != 6) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {

                string _agentCode = "";
                string _selectedCompany = "";
                _selectedCompany = __compType;
                string _levelSet = "";
                decimal _amt = 0;

                string _startDate = (__FDate == null) ? "" : ((DateTime)__FDate).ToString(STR_DATETIME);
                string _endDate = (__TDate == null) ? "" : ((DateTime)__TDate).ToString(STR_DATETIME);
                string _lineGrp = "";

                string strExtend = "";
                strExtend = string.Format("pReport={0}&pAgentCodeIn={1}&pSelectedCompany={2}&pFDate={3}&pTDate={4}&pYearMth={5}&pAmt={6}&pLevelSet={7}&pLineGrp={8}&pGroupByCardCode={9}&pKioskType={10}",
                                "Rolling2", __agentCodeIn, _selectedCompany, _startDate, _endDate, __yearMth, Convert.ToString(_amt),
                                _levelSet, _lineGrp, "N", "Y");
                ToGenAccessToken(strExtend);
            }
        }

        //借貸現況表
        private void ExportAtRptMarkerReport(NameValueCollection __valCollect) {

            string _lineGrp = "";
            string _shift = "";
            string _agentCode = "";
            string _agentCName = "";
            string _agentSubLevelCName = "";
            string _agentLevel = "0";
            string _tbShowLineGrp = "";
            string _includeOthLineGrp = "N";
            string __expiredNotReturnedMarkerOnly = string.Empty;
            int? _overDueDays = null;

            if (__valCollect["pSearchType"] is string) __searchType = __valCollect["pSearchType"].ToString(); // O is 未歸還  C 已歸還
            if (__valCollect["pExpiredNotReturnedMarkerOnly"] is string) __expiredNotReturnedMarkerOnly = __valCollect["pExpiredNotReturnedMarkerOnly"].ToString();

            if (string.IsNullOrEmpty(__agentCodeIn) || string.IsNullOrEmpty(__compType) ||
                 string.IsNullOrEmpty(__showSubLevel) || string.IsNullOrEmpty(__expiredNotReturnedMarkerOnly)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                // Y is 全部   N is 過期M
                if (__expiredNotReturnedMarkerOnly == "Y") {
                    if (__searchType == "")
                        __searchType = "O"; // O is 未歸還  C 已歸還
                } else {
                    if (__searchType == "")
                        __searchType = "O";
                }

                string _Date = (__Date == null) ? "" : ((DateTime)__Date).ToString(STR_DATE);

                string _selectedCompany = "";
                if (__compType == "0") {
                    //int[] _temp = _wcf.GetMCompany().Where(q => q.wStatus == "A" && q.wNotForRolling == 0).Select(q => q.wCompNo).ToArray<int>();
                    _selectedCompany = string.Join(",", StaticSysInfo.mCompany.Where(q => q.wStatus == 'A' && q.wNotForRolling == 0).Select(q => q.wCompNo).ToArray<int>()).ToString();
                    //int[] _compArr = _wcf.GetMCompany().Where(q => q.wStatus == "A" && q.wNotForRolling == 0).Select(q => q.wCompNo).ToArray<int>();
                    if (_selectedCompany == "") _selectedCompany = null;
                } else {
                    int pCompNo = int.Parse(__compType);
                    _selectedCompany = string.Join(",", StaticSysInfo.mCompany.Where(q => q.wStatus == 'A' && q.wNotForRolling == 0 && q.wCompNo == pCompNo).Select(q => q.wCompNo).ToArray<int>());
                    if (_selectedCompany == "") _selectedCompany = null;
                }

                _agentCode = _webApiInfo.GetAgentByCodeIn(__agentCodeIn).FirstOrDefault().wAgentCode;
                _agentCName = _webApiInfo.GetAgentByCodeIn(__agentCodeIn).FirstOrDefault().wCName;

                string strExtend = string.Format("pReport={0}&pAgentCodeIn={1}&pIOUType={2}&pSearchType={3}&pCompanies={4}&pRefNo={5}&pSettleDate={6}&pLineGrp={7}&pShift={8}&pAgentID={9}&" +
                                          "pAgentCName={10}&pShowSubLevel={11}&pShowOverDueOnly={12}&pAgentSubLevelCName={13}&pShowLevel={14}&pShowLineGrp={15}&pIncludeOthLineGrp={16}&" +
                                          "pOverDueDays={17}&pKioskType={18}",
                             "RMARKERRPT", __agentCodeIn, "", __searchType, _selectedCompany, "", _Date, _lineGrp, _shift, _agentCode, _agentCName, __showSubLevel, __expiredNotReturnedMarkerOnly,
                             _agentSubLevelCName, _agentLevel, _tbShowLineGrp, _includeOthLineGrp, _overDueDays, "Y");

                ToGenAccessToken(strExtend);
            }

        }

        // 借貸提存表 (rpt link)
        private void ExportRptMarkerTran(NameValueCollection __valCollect) {

            string _lineGrp = "";
            string _agentCode = "";
            string _agentCName = "";
            string __iouType = "";
            string _startDate = (__FDate == null) ? "" : ((DateTime)__FDate).ToString(STR_DATETIME);
            string _endDate = (__TDate == null) ? "" : ((DateTime)__TDate).ToString(STR_DATETIME);
            string _selectedCompany = "";

            if (__valCollect["pIOUType"] is string) __iouType = __valCollect["pIOUType"].ToString(); // 借貸提存表 (rpt link) ExportRptMarkerTran  A is 全部 S is 股本  I is IOU CI is 公司IOU

            if (string.IsNullOrEmpty(__compType) || string.IsNullOrEmpty(__showSubLevel) || string.IsNullOrEmpty(__iouType)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {

                if (__iouType == "A")
                    __iouType = "";

                if (__compType == "0") {
                    _selectedCompany = string.Join(",", StaticSysInfo.mCompany.Where(q => q.wStatus == 'A' && q.wNotForRolling == 0).Select(q => q.wCompNo).ToArray<int>()).ToString();
                    //int[] _compArr = _wcf.GetMCompany().Where(q => q.wStatus == "A" && q.wNotForRolling == 0).Select(q => q.wCompNo).ToArray<int>();
                    if (_selectedCompany == "") _selectedCompany = null;
                } else {
                    int pCompNo = int.Parse(__compType);
                    _selectedCompany = string.Join(",", StaticSysInfo.mCompany.Where(q => q.wStatus == 'A' && q.wNotForRolling == 0 && q.wCompNo == pCompNo).Select(q => q.wCompNo).ToArray<int>());
                    if (_selectedCompany == "") _selectedCompany = null;
                }

                if (__agentCodeIn != "") {
                    _agentCode = _webApiInfo.GetAgentByCodeIn(__agentCodeIn).FirstOrDefault().wAgentCode;
                    _agentCName = _webApiInfo.GetAgentByCodeIn(__agentCodeIn).FirstOrDefault().wCName;
                }

                string strExtend = string.Format("pReport={0}&pAgentCodeIn={1}&pCompanies={2}&pFDate={3}&pTDate={4}&pIOUType={5}&pRefNo={6}&pLineGrp={7}&pAgentID={8}&" +
                                                 "pAgentCName={9}&pShowSubLevel={10}&pKioskType={11}",
                               "RMARKERTRANRPT", __agentCodeIn, _selectedCompany, _startDate, _endDate, __iouType, "", _lineGrp, _agentCode, _agentCName, __showSubLevel, "Y");

                ToGenAccessToken_Excel(strExtend);
            }
        }
        // 消費管理->報表
        private void ExportRptExpenseTran() {
            int __pxCompNo = 0;
            string __pxCageCodeIn = "";
            string _prtGrp = "";
            string _agentCode = "";
            string _lineGrp = "";
            string _refNo = "";
            string _roomNo = "";
            string _expSite = "ALL";
            string _expCode = "";

            if (string.IsNullOrEmpty(__compType)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                DateTime _rtn = (__TDate == null) ? System.DateTime.MinValue : (DateTime)__TDate;
                _rtn = _rtn.AddHours(23);
                _rtn = _rtn.AddMinutes(59);
                _rtn = _rtn.AddSeconds(59);

                string _startDate = (__FDate == null) ? "" : ((DateTime)__FDate).ToString(STR_DATETIME);
                string _endDate = (_rtn == null) ? "" : ((DateTime)_rtn).ToString(STR_DATETIME);


                __pxCompNo = int.Parse(__compType);

                if (__pxCompNo != 0)
                    __pxCageCodeIn = StaticSysInfo.mCompany.Where(q => q.wStatus == 'A' && q.wNotForRolling == 0 && q.wCompNo == __pxCompNo).Cast<GetCompanyResult>().FirstOrDefault().RowID.ToString();

                if (__agentCodeIn != "")
                    _agentCode = _webApiInfo.GetAgentByCodeIn(__agentCodeIn).FirstOrDefault().wAgentCode;

                string strExtend = "";
                strExtend = string.Format("pReport={0}&pCompNo={1}&pCageCodeIn={2}&pExpCode={3}&pPrtGrp={4}" +
                                               "&pFDate={5}&pTDate={6}&pLineGrp={7}&pAgentCode={8}&pYearMth={9}&pVoucherNo={10}" +
                                               "&pRoomNo={11}&pExpSite={12}&&pKioskType={13}"
                                               , "rExpenseTranKioskReport", __pxCompNo, __pxCageCodeIn, _expCode, _prtGrp
                                               , _startDate, _endDate
                                               , _lineGrp, __agentCodeIn, "", _refNo, _roomNo, _expSite, "Y");

                //ToGenAccessToken_Excel(strExtend);
                ToGenAccessToken(strExtend);
            }
        }

        //碼佣糧單
        private void ExportAtRptSalarySummary() {

            if (string.IsNullOrEmpty(__agentCodeIn) || string.IsNullOrEmpty(__yearMth)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetSettleTranByAgentCodeInYearMthResult> _Lst = _webApiInfo.GetSettleTranByAgentCodeInYearMth(__yearMth, __agentCodeIn);
                if (_Lst.Any()) {

                    GetSettleTranByAgentCodeInYearMthResult __workingRecord = new GetSettleTranByAgentCodeInYearMthResult();
                    GetSettleTranByAgentCodeInYearMthResult _temp = _Lst.FirstOrDefault();
                    __workingRecord.wAgentCodeIn = _temp.wAgentCodeIn.ToString();
                    __workingRecord.wYearMth = _temp.wYearMth.ToString();
                    __workingRecord.wPaidCompNo = _temp.wPaidCompNo;
                    __workingRecord.wLineGrp = _temp.wLineGrp.ToString();
                    __workingRecord.wPaidBy = _temp.wPaidBy;
                    __workingRecord.wLocationGrp = _Lst.Where(q => q.wLocationGrp == "mac01").Any() ? "mac01" : _temp.wLocationGrp;
                    string strExtend = string.Format("pReport={0}&pAgentCodeIns={1}&pYearMth={2}&pCompNo={3}&pLineGrp={4}&pUpdBy={5}&pKioskType={6}&pWatermark=PREVIEW&pLocationGrp={7}&" +
                                                     "pIsIncludeSummaryDownDtl={8}&pIsIncludeFoodDrinkBF={9}&pIsIncludeMarkerRpt={10}&pIsIncludeExpenseBF={11}",
                                        "rSalarySummary", __workingRecord.wAgentCodeIn,
                                        __workingRecord.wYearMth,
                                        __workingRecord.wPaidCompNo,
                                        __workingRecord.wLineGrp,
                                        __workingRecord.wPaidBy, "Y", __workingRecord.wLocationGrp,
                                        "Y", "Y", "Y", "Y"
                                        );

                    ToGenAccessToken(strExtend);
                } else
                    PrintKioskNotRecord();
            }
        }

        UtilInfo _utilInfo = new UtilInfo();
        private void ToGenAccessToken(string pParam) {
            RollsMary.Data.RequestModels.GenAccessTokenRt _rt = new Data.RequestModels.GenAccessTokenRt() { pParam = pParam };
            string _token = _utilInfo.GenAccessToken(_rt, ref _errMsg_wcf);
            Run_ActiveReport("token=" + _token);
        }

        private void Run_ActiveReport(string pParam) {
            Uri uri = HttpContext.Current.Request.Url;
            // For Test
            // Response.Redirect(String.Format("http://{0}/RollsMary.WebAPI/ActiveReport.aspx?{1}", uri.Host + ":" + uri.Port, pParam));
            Response.Redirect(String.Format("http://{0}/ActiveReport.aspx?{1}", uri.Host + ":" + uri.Port, pParam));
        }

        private void ToGenAccessToken_Excel(string pParam, int filterRowNumber = 0) {
            RollsMary.Data.RequestModels.GenAccessTokenRt _rt = new Data.RequestModels.GenAccessTokenRt() { pParam = pParam };
            string _token = _utilInfo.GenAccessToken(_rt, ref _errMsg_wcf);
            if (_rt.pParam.Trim().ToLower().Contains("pkiosktype=y"))  // Export to PDF
                _token += "&isExportPDF=Y";
            Run_ExcelExport("token=" + _token, filterRowNumber);
        }

        private void Run_ExcelExport(string pParam, int filterRowNumber = 0) {

            Uri uri = HttpContext.Current.Request.Url;
            // For Test
            //Response.Redirect(String.Format("http://{0}/RollsMary.WebAPI/ExcelExport.aspx?{1}", uri.Host + ":" + uri.Port, pParam));
            Response.Redirect(String.Format("http://{0}/ExcelExport.aspx?{1}", uri.Host + ":" + uri.Port, pParam));

        }


        protected class RollInfoComparer : IEqualityComparer<GetCounterRollInfoResult> {
            public bool Equals(GetCounterRollInfoResult x, GetCounterRollInfoResult y) {
                return (x.rAgentCode == y.rAgentCode && x.rCName == y.rCName && x.rEName == y.rEName);
            }

            public int GetHashCode(GetCounterRollInfoResult obj) {
                return obj.rAgentCode.GetHashCode() * obj.rCName.GetHashCode() * obj.rEName.GetHashCode();
            }
        }

        private void PrintKioskNotRecord() {
            XElement __responseXml = new XElement("Empty");
            __responseXml = new XElement("result",
                               new XElement("Msg", "Success"),
                               new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                               new XElement("Count", 0));

            Response.Write(__responseXml.ToString());

        }
    }
}