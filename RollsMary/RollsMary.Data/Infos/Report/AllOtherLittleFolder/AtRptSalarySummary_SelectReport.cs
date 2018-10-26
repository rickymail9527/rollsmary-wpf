using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.ReportTemplate.ActiveReport;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 碼佣糧單
    /// ExportAtRptSalarySummary_Select
    /// </summary>
    public class AtRptSalarySummary_SelectReport : BaseActiveReport, IActiveReport {

        List<GetRptLangResult> __langList;
        public AtRptSalarySummary_SelectReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
            _info = new ReportInfo();
        }

        private ReportInfo _info;

        public byte[] ExportPDFReport() {
            string _useOldFormat = "N";
            string _LocationGrp = "";

            var sysTable = _info.GetRptSysTableFirst("NEW_RPTSETTLE_START_YEARMTH");
            string _startYearMth = string.Empty;
            if (sysTable != null) {
                _startYearMth = sysTable.wValue;
            }
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pUseOldFormat"] is string) _useOldFormat = __valCollect["pUseOldFormat"].ToString();
            if (__valCollect["pLocationGrp"] is string) _LocationGrp = __valCollect["pLocationGrp"].ToString();
            if (string.Compare(pYearMth, _startYearMth) < 0 || _useOldFormat == "Y") {  // pYearMth < _startYearMth
                return ExportAtRptSalarySummary();
            } else {
                if (_LocationGrp == "mac01") {
                    return ExportAtRptSalarySummary_V2();
                } else {
                    return ExportAtRptSalarySummary_V2_Foreign();
                }
            }
            return EmptyPDFDocument;
        }

        private byte[] ExportAtRptSalarySummary() {
            string pTryRunMode = "";
            string pIsIncludeSummaryDownDtl = "Y";
            string pIsIncludeFoodDrinkBF = "Y";
            string pIsIncludeMarkerRpt = "Y";
            string pIsIncludeExpenseBF = "Y";
            string pIsIncludeMthEndExpense = "Y";
            string pLocationGrpDtl = "";

            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pAgentCodeIns"] is string) pAgentCodeIns = __valCollect["pAgentCodeIns"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pUpdBy"] is string) pUpdBy = __valCollect["pUpdBy"].ToString();
            if (__valCollect["pWatermark"] is string) pWatermark = __valCollect["pWatermark"].ToString();
            if (__valCollect["pKioskType"] is string) pKioskType = __valCollect["pKioskType"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pTryRunMode"] is string) pTryRunMode = __valCollect["pTryRunMode"].ToString();
            if (__valCollect["pIsIncludeSummaryDownDtl"] is string) pIsIncludeSummaryDownDtl = __valCollect["pIsIncludeSummaryDownDtl"].ToString();
            if (__valCollect["pIsIncludeFoodDrinkBF"] is string) pIsIncludeFoodDrinkBF = __valCollect["pIsIncludeFoodDrinkBF"].ToString();
            if (__valCollect["pIsIncludeMarkerRpt"] is string) pIsIncludeMarkerRpt = __valCollect["pIsIncludeMarkerRpt"].ToString();
            if (__valCollect["pIsIncludeExpenseBF"] is string) pIsIncludeExpenseBF = __valCollect["pIsIncludeExpenseBF"].ToString();
            if (__valCollect["pIsIncludeMthEndExpense"] is string) pIsIncludeMthEndExpense = __valCollect["pIsIncludeMthEndExpense"].ToString();
            if (__valCollect["pLocationGrpDtl"] is string) pLocationGrpDtl = __valCollect["pLocationGrpDtl"].ToString();

            //pCompNo = 10;
            //pYearMth = "201206";
            //pAgentCodeIns = "1000000158";
            // mCompany _comp = _info.GetMCompany().Where(q => q.wCompNo == pCompNo).FirstOrDefault();
            var _comp = _info.GetCompany(pCompNo);
            //mUsr _usr = _info.GetMUsrByRowID(Convert.ToInt64(pUpdBy)).FirstOrDefault();
            var _usr = _info.GetMUsrById(Convert.ToInt64(pUpdBy));
            List<GetCountryForReportResult> _locGrpLst = _info.GetCountryForReport("").ToList();


            AtRptSalarySummary rptSalarySummary = new AtRptSalarySummary();

            List<GetRptMthEndResult> _monthEndLst = _info.GetMthEndRptHeader(0, string.Empty, pYearMth, pAgentCodeIns, pLineGrp, "N", pLocationGrp, pTryRunMode).Where(q => q.wCompNo != 30 && q.wCompNo != 35).ToList();
            //List<spqGetCounterRollInfoResult> _RollDataLst = _info.GetCounterRollInfo(pCompNo, bCageCodeIn, pDate, pShift, pLineGrp).Distinct(new RollInfoComparer()).OrderBy(x => x.rAgentCode).ToList();
            List<GetRptMthEndResult> _monthEndDtlLst = _info.GetMthEndRptDetail(0, string.Empty, pYearMth, pAgentCodeIns, pLineGrp, "N", pLocationGrp, pTryRunMode).OrderBy(q => q.wSettleLevel).ThenBy(q => q.wDnAgentCode).ThenBy(q => q.wCompNo).ToList();

            // 人民幣俾**
            _monthEndDtlLst.ForEach(delegate (GetRptMthEndResult row) {
                row.wAgentCName = row.wAgentCName + (row.wCurrCode.ToUpper() == "RMB" ? "*" : "");
            });

            if (_monthEndLst.Count() > 0 || _monthEndDtlLst.Count() > 0) {
                // **********************************************************************************************************************
                // First Page
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = pYearMth.Substring(0, 4), PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = pYearMth.Substring(4, 2), PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = _monthEndLst.FirstOrDefault().wAgentCode, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = _monthEndLst.FirstOrDefault().wAgentCName, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompCName", Value = (_comp != null ? _comp.wCName : ""), PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pUpdByCName", Value = (_usr != null ? _usr.wCName : ""), PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });

                if (_monthEndLst.Count() > 0) {
                    foreach (var item in _monthEndLst) {
                        item.wC_Roll = item.wC_Roll == 0 ? null : item.wC_Roll / 10000;
                        item.wS_Roll = item.wS_Roll == 0 ? null : item.wS_Roll / 10000;
                        item.wI_Roll = item.wI_Roll == 0 ? null : item.wI_Roll / 10000;
                        item.wCI_Roll = item.wCI_Roll == 0 ? null : item.wCI_Roll / 10000;
                        item.wCurTotExp = item.wCurTotExp == 0 ? null : -1 * item.wCurTotExp;
                        item.wCurTotExp_Card = item.wCurTotExp_Card == 0 ? null : -1 * item.wCurTotExp_Card;
                        item.wExpRemain = item.wExpRemain == 0 ? null : -1 * item.wExpRemain;
                        item.wPenaltyDeduct = item.wPenaltyDeduct == 0 ? null : -1 * item.wPenaltyDeduct;
                    }
                }

                if (_monthEndDtlLst.Count() > 0) {
                    foreach (var item in _monthEndDtlLst) {
                        item.wC_Roll = item.wC_Roll == 0 ? null : item.wC_Roll / 10000;
                        item.wS_Roll = item.wS_Roll == 0 ? null : item.wS_Roll / 10000;
                        item.wI_Roll = item.wI_Roll == 0 ? null : item.wI_Roll / 10000;
                        item.wCI_Roll = item.wCI_Roll == 0 ? null : item.wCI_Roll / 10000;
                    }
                }

                rptSalarySummary.SetParam(_monthEndLst);
                rptSalarySummary.DataSource = _monthEndLst;

                //rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = "AA1", PromptUser = false });
                //rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = "周生", PromptUser = false });
                Bitmap _watermark = new Bitmap(1000, 800);
                Graphics _g = Graphics.FromImage(_watermark);
                StringFormat _strFormat = new StringFormat();
                _strFormat.Alignment = StringAlignment.Center;
                _strFormat.LineAlignment = StringAlignment.Center;
                _g.DrawString(pWatermark, new Font("Tahoma", 120), Brushes.LightGray, new RectangleF(0, 0, 1000, 800), _strFormat);
                rotateImage(_watermark, 45);

                if (!string.IsNullOrEmpty(pWatermark)) rptSalarySummary.Watermark = _watermark;
                rptSalarySummary.Run(false);

                // **********************************************************************************************************************
                // Include Summary Downline Detail
                AtRptSalarySummaryDownDtl rptSalarySummaryDownDtl = new AtRptSalarySummaryDownDtl();
                if (pIsIncludeSummaryDownDtl == "Y") {
                    //List<spqGetCounterRollInfoResult> _RollDataLst = _info.GetCounterRollInfo(pCompNo, bCageCodeIn, pDate, pShift, pLineGrp).Distinct(new RollInfoComparer()).OrderBy(x => x.rAgentCode).ToList();
                    rptSalarySummaryDownDtl.SetParam(_monthEndDtlLst);
                    rptSalarySummaryDownDtl.DataSource = _monthEndDtlLst;
                    rptSalarySummaryDownDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = pYearMth.Substring(0, 4), PromptUser = false });
                    rptSalarySummaryDownDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = pYearMth.Substring(4, 2), PromptUser = false });
                    rptSalarySummaryDownDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });

                    if (!string.IsNullOrEmpty(pWatermark)) rptSalarySummaryDownDtl.Watermark = _watermark;
                    rptSalarySummaryDownDtl.Run(false);

                    rptSalarySummary.Document.Pages.AddRange(rptSalarySummaryDownDtl.Document.Pages);
                }

                // **********************************************************************************************************************
                //** FoodDrink start
                if (pIsIncludeFoodDrinkBF == "Y") {
                    List<GetRptFoodDrinkBFResult> _lst = new List<GetRptFoodDrinkBFResult>();
                    string pShowReturn = "N";
                    if (pYearMth != "" && pYearMth.Length == 6 && _monthEndLst.Count > 0) {
                        string _year = pYearMth.Substring(0, 4);
                        string _month = pYearMth.Substring(4, 2);
                        DateTime _yearMonthDt = new DateTime(Convert.ToInt32(_year), Convert.ToInt32(_month), 1);
                        _yearMonthDt = _yearMonthDt.AddMonths(1);
                        _year = _yearMonthDt.Year.ToString();
                        _month = _yearMonthDt.Month.ToString("00");

                        _lst = _info.GetFoodDrinkBF(0, "", (_monthEndLst.Where(q => q.wAgentCode != null && q.wAgentCode != "").FirstOrDefault().wAgentCodeIn) ?? "", _year, _month, "",
                                        pShowReturn, "N", pLineGrp, pLocationGrp, "N").ToList<GetRptFoodDrinkBFResult>();
                    }

                    if (_lst.Count > 0) {
                        if (pCompNo == 0)
                            pCompaniesStr = Lang.typeCompAll;
                        //else if (_info.GetMCompany().Where(q => q.wCompNo == pCompNo).Any())
                        //    pCompaniesStr = string.Join(",", _info.GetMCompany().Where(q => q.wCompNo == pCompNo).Select(q => q.wCName).ToArray<string>());
                        else {
                            var comStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                            if (!string.IsNullOrEmpty(comStr)) pCompaniesStr = comStr;
                        }

                        char[] _ALChars = "DEFGHI".ToCharArray();

                        AtRptSalarySummaryFoodDrinkBF rptSalarySummaryFoodDrinkBF = new AtRptSalarySummaryFoodDrinkBF();
                        rptSalarySummaryFoodDrinkBF.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = pYearMth.Substring(0, 4), PromptUser = false });
                        rptSalarySummaryFoodDrinkBF.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = pYearMth.Substring(4, 2), PromptUser = false });
                        if (!string.IsNullOrEmpty(pWatermark)) rptSalarySummaryFoodDrinkBF.Watermark = _watermark;
                        if (pLineGrp.ToUpper() == "Q") {
                            rptSalarySummaryFoodDrinkBF.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pdesc", Value = "", PromptUser = false });
                        } else {
                            rptSalarySummaryFoodDrinkBF.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pdesc", Value = Lang.txtExpStatement, PromptUser = false });
                        }
                        rptSalarySummaryFoodDrinkBF.DataSource = _lst;

                        rptSalarySummaryFoodDrinkBF.Run(false);
                        rptSalarySummary.Document.Pages.AddRange(rptSalarySummaryFoodDrinkBF.Document.Pages);
                    }
                    //** FoodDrank End
                }

                // **********************************************************************************************************************
                //** Marker Report
                if (pIsIncludeMarkerRpt == "Y") {
                    NameValueCollection _queryString = new NameValueCollection();
                    _queryString.Add("pAgentCodeIn", pAgentCodeIns);
                    //_queryString.Add("pCompanies", string.Join(",", _info.GetMCompany().Where(q => q.wStatus.Equals("A")).Select(q => q.wCompNo).ToArray<int>()));
                    _queryString.Add("pCompanies", string.Join(",", _info.GetRptCompanyList(0, pLocationGrp, "A").Select(q => q.wCompNo).ToArray<int>()));
                    _queryString.Add("pShowAll", "");
                    _queryString.Add("pShowReturn", "N");
                    _queryString.Add("pRefNo", "");
                    _queryString.Add("pSettleDate", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATE));
                    _queryString.Add("pLineGrp", pLineGrp);
                    _queryString.Add("pIOUType", "N");
                    _queryString.Add("pSearchType", "O");
                    _queryString.Add("pShowSubLevel", "Y");
                    _queryString.Add("pShift", "3");
                    _queryString.Add("pShowOverDueOnly", "N");
                    _queryString.Add("pShowLevel", "0");

                    var rpt = new AtRptMarkerReport(_queryString);

                    Document _doc = rpt.ExportDoc();
                    if (!_doc.Equals(new Document())) {
                        rptSalarySummary.Document.Pages.AddRange(_doc.Pages);
                    }
                    //** Marker End
                }

                // **********************************************************************************************************************
                //** ExpenseBF_Sum start
                List<GetRptExpenseBF_SumResult> _ExpenseBF_SumLst = new List<GetRptExpenseBF_SumResult>();
                if (pIsIncludeExpenseBF == "Y") {
                    if (pYearMth != "" && pYearMth.Length == 6) {
                        string _year = pYearMth.Substring(0, 4);
                        string _month = pYearMth.Substring(4, 2);
                        DateTime _yearMonthDt = new DateTime(Convert.ToInt32(_year), Convert.ToInt32(_month), 1);
                        //_yearMonthDt = _yearMonthDt.AddMonths(1);
                        _year = _yearMonthDt.Year.ToString();
                        _month = _yearMonthDt.Month.ToString("00");

                        _ExpenseBF_SumLst = _info.GetExpenseBF_Sum(pAgentCodeIns, _year, _month, pLineGrp, pLocationGrp).ToList<GetRptExpenseBF_SumResult>();
                    }

                    if (_ExpenseBF_SumLst.Count > 0) {
                        var _mAgent = _info.GetAgentByCodeIn(pAgentCodeIns).FirstOrDefault();
                        string _AgentCode_Display;
                        string _wCName;

                        _AgentCode_Display = _mAgent.wAgentCode_Display;
                        _wCName = _mAgent.wCName;

                        AtRptExpenseBF_Sum rptExpenseBF_Sum = new AtRptExpenseBF_Sum();
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCodeIn", Value = pAgentCodeIns, PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = pYearMth.Substring(0, 4), PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = pYearMth.Substring(4, 2), PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLineGrp", Value = pLineGrp, PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pUpAgentCode_Display", Value = _AgentCode_Display, PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pUpCName", Value = _wCName, PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });

                        List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, "rExpenseBFDownLineSum");
                        langDict = new Dictionary<string, string>();
                        AddLangDict("txtTitle", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitle", Lang.typeREXPENSEBFSUMRPT_Report, "rExpenseBFDownLineSum"));    //下線欠前消費報表
                        AddLangDict("txtWarning", Lang.txtWarningExpense);                                                                                             // **下線消費欠款必需由上線承擔
                        AddLangDict("txtYearMth", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtYearMth", Lang.wMontly, "rExpenseBFDownLineSum"));                    //月份:
                        AddLangDict("txtPrtDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrtDate", Lang.txtPrintDate, "rExpenseBFDownLineSum"));                 // 列印日期:
                        AddLangDict("txtPrintedSite", _info.GetRptTranslatedCode(_langLst, pLangCode, "txlblPrintedSite", Lang.txtPrintLocation, "rExpenseBFDownLineSum"));         // 列印地點
                        AddLangDict("txtPage", _info.GetRptTranslatedCode(_langLst, pLangCode, "lblPage", Lang.wPrtPage, "rExpenseBFDownLineSum"));                         //頁數:
                        AddLangDict("txtAgentCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "lblAgentCode", Lang.txtAgentCode, "rExpenseBFDownLineSum"));           // 戶口
                        AddLangDict("txtAgentName", _info.GetRptTranslatedCode(_langLst, pLangCode, "lblAgentName", Lang.txtAgentName, "rExpenseBFDownLineSum"));           //名稱
                        AddLangDict("txtCurrCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "lblCurrCode", Lang.wCurrCode, "rExpenseBFDownLineSum"));                // 貨幣
                        AddLangDict("txtInAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "lblInAmt", Lang.txtBFExpenseWithDnAgent, "rExpenseBFDownLineSum"));        // 欠前消費(包下線)
                        AddLangDict("txtTotSetAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "lblTotSetAmt", Lang.txtShowSettle, "rExpenseBFDownLineSum"));              //已歸還
                        AddLangDict("txtCurBalAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "lblCurBalAmt", Lang.wCurExpRemain, "rExpenseBFDownLineSum"));          // 當月新增欠費
                        AddLangDict("txtBalAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "lblBalAmt", Lang.wTotExpRemain, "rExpenseBFDownLineSum"));                // 欠費總數
                        AddLangDict("txtExpYearMth", _info.GetRptTranslatedCode(_langLst, pLangCode, "lblExpYearMth", Lang.wBFExpByMth, "rExpenseBFDownLineSum"));          // 欠費月份
                        AddLangDict("txtTotBalAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotBalAmt", Lang.txtSum, "rExpenseBFDownLineSum"));                  //總和
                        rptExpenseBF_Sum.SetParam(langDict, pLangCode);

                        rptExpenseBF_Sum.DataSource = _ExpenseBF_SumLst;

                        rptExpenseBF_Sum.Run(false);
                        rptSalarySummary.Document.Pages.AddRange(rptExpenseBF_Sum.Document.Pages);
                    }
                    //** ExpenseBF_Sum End
                }
                //** Mth End Expense **********************************************************
                List<GetRptMthEndExpenseDtlResult> _rptMthEndExpenseDtlLocGrpLst = new List<GetRptMthEndExpenseDtlResult>();

                List<GetRptMthEndExpenseDtlResult> _rptMthEndExpenseDtlLst = new List<GetRptMthEndExpenseDtlResult>();
                List<GetRptMthEndExpenseResult> _rptMthEndExpenseLst = new List<GetRptMthEndExpenseResult>();
                List<GetRptMthEndExpense2Result> _rptMthEndExpenseLst2 = new List<GetRptMthEndExpense2Result>();
                string _newMthEndFormat = "N";
                if (_info.GetSysValueByItemCode("IS_ENABLE_NEW_MTHEXPENSE_REPORT") == "Y") {
                    _newMthEndFormat = "Y";
                }

                List<string> _LocationGrpLst = new List<string>();
                string _pLocGrp = string.Empty;

                if (pLocationGrpDtl == string.Empty) {
                    //for Loop location
                    _LocationGrpLst = _locGrpLst.Select(q => q.wLocationGrp).ToList();
                    _pLocGrp = string.Empty;
                } else {
                    _LocationGrpLst.Add(pLocationGrp);
                    _pLocGrp = pLocationGrp;
                }

                if (pIsIncludeMthEndExpense == "Y") {
                    string _year = string.Empty;
                    string _month = string.Empty;

                    if (pYearMth != "" && pYearMth.Length == 6) {
                        _year = pYearMth.Substring(0, 4);
                        _month = pYearMth.Substring(4, 2);
                        DateTime _yearMonthDt = new DateTime(Convert.ToInt32(_year), Convert.ToInt32(_month), 1);
                        //_yearMonthDt = _yearMonthDt.AddMonths(1);
                        _year = _yearMonthDt.Year.ToString();
                        _month = _yearMonthDt.Month.ToString("00");
                        _rptMthEndExpenseDtlLocGrpLst = _info.GetRptMthEndExpenseDtl(_pLocGrp, pAgentCodeIns, _year, _month).ToList<GetRptMthEndExpenseDtlResult>();
                        // 月結綜合版 : looping call
                        //if (_newMthEndFormat != "Y") {
                        //    _rptMthEndExpenseLst = _info.GetRptMthEndExpense(pLocationGrp, pAgentCodeIns, _year, _month, pTryRunMode).ToList<GetRptMthEndExpenseResult>();
                        //}
                        //else {
                        //    _rptMthEndExpenseLst2 = _info.GetRptMthEndExpense2(pLocationGrp, pAgentCodeIns, _year, _month, pTryRunMode).ToList<GetRptMthEndExpense2Result>();
                        //}
                    }

                    if (_rptMthEndExpenseDtlLocGrpLst.Count > 0) {
                        var _mAgent = _info.GetAgentByCodeIn(pAgentCodeIns).FirstOrDefault();
                        string _AgentCode_Display;
                        string _wCName;

                        _AgentCode_Display = _mAgent.wAgentCode_Display;
                        _wCName = _mAgent.wCName;

                        // Start 月結綜合版 looping
                        foreach (string _tmpLocGrp in _LocationGrpLst) {
                            _rptMthEndExpenseDtlLst = _rptMthEndExpenseDtlLocGrpLst.Where(q => q.wLocationGrp == _tmpLocGrp).ToList();

                            if (_rptMthEndExpenseDtlLst.Count == 0)
                                continue;

                            if (_newMthEndFormat != "Y") {
                                _rptMthEndExpenseLst = _info.GetRptMthEndExpense(_tmpLocGrp, pAgentCodeIns, _year, _month, pTryRunMode).ToList<GetRptMthEndExpenseResult>();
                            } else {
                                _rptMthEndExpenseLst2 = _info.GetRptMthEndExpense2(_tmpLocGrp, pAgentCodeIns, _year, _month, pTryRunMode).ToList<GetRptMthEndExpense2Result>();
                            }


                            if (_newMthEndFormat != "Y") {
                                AtRptMthEndExpenseTran _rptMthEndExpenseTran = new AtRptMthEndExpenseTran();

                                List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, "rMthEndExpenseTran");
                                langDict = new Dictionary<string, string>();
                                AddLangDict("txtTitle", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitle", "", "rMthEndExpenseTran"));
                                AddLangDict("txtDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDate", "", "rMthEndExpenseTran"));                //列印日期: 
                                AddLangDict("txtLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLocation", "", "rMthEndExpenseTran"));        //地區:
                                AddLangDict("txtCurrCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCurrCode", "", "rMthEndExpenseTran"));       //貨幣:
                                AddLangDict("txtDateFrom", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDateFrom", "", "rMthEndExpenseTran"));       //日期 由:
                                AddLangDict("txtDateTo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDateTo", "", "rMthEndExpenseTran"));           //到:
                                AddLangDict("txtAgentCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentCode", "", "rMthEndExpenseTran"));     //戶主:
                                AddLangDict("txtAgentCName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentCName", "", "rMthEndExpenseTran"));   //戶名:

                                AddLangDict("txtDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDate", "", "rMthEndExpenseTran"));           //日期
                                AddLangDict("txtExpGroup", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtExpGroup", "", "rMthEndExpenseTran"));   //類別
                                AddLangDict("txtCageName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCageName", "", "rMthEndExpenseTran"));   //場館
                                AddLangDict("txtExpType", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtExpType", "", "rMthEndExpenseTran"));     //類型
                                AddLangDict("txtRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRemark", "", "rMthEndExpenseTran"));       //備註
                                AddLangDict("txtQty", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtQty", "", "rMthEndExpenseTran"));             //數量
                                AddLangDict("txtPrice", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrice", "", "rMthEndExpenseTran"));         //單價
                                AddLangDict("txtTotAmount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotAmount", "", "rMthEndExpenseTran")); //總額

                                AddLangDict("txtTotAmount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotAmount", "", "rMthEndExpenseTran"));               // "總消費:"
                                AddLangDict("txtOverSpentRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtOverSpentRemark", "", "rMthEndExpenseTran"));   // "* 超額消費會在月息扣除"

                                AddLangDict("txtPage", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPage", "", "rMthEndExpenseTran"));           //"頁數: ";
                                AddLangDict("txtUpdBy", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUpdBy", "", "rMthEndExpenseTran"));           //"經手人:";

                                AddLangDict("txtOverSpentExp", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtOverSpentExp", "", "rMthEndExpenseTran"));
                                AddLangDict("txtExpiredExp", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtExpiredExp", "", "rMthEndExpenseTran"));
                                AddLangDict("txtAmtShouldPaid", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAmtShouldPaid", "", "rMthEndExpenseTran"));
                                AddLangDict("txtBonusPoint", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBonusPoint", "", "rMthEndExpenseTran"));
                                AddLangDict("txtBFBonusPoint", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBFBonusPoint", "", "rMthEndExpenseTran"));
                                AddLangDict("txtBonusPointThisMth", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBonusPointThisMth", "", "rMthEndExpenseTran"));
                                AddLangDict("txtTotBonusPoint", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotBonusPoint", "", "rMthEndExpenseTran"));
                                AddLangDict("txtSumExpense", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSumExpense", "", "rMthEndExpenseTran"));
                                AddLangDict("txtCardExpense", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCardExpense", "", "rMthEndExpenseTran"));
                                AddLangDict("txtTotExpense", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotExpense", "", "rMthEndExpenseTran"));
                                AddLangDict("txtExpBal", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtExpBal", "", "rMthEndExpenseTran"));
                                AddLangDict("txtExpDueDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtExpDueDate", "", "rMthEndExpenseTran"));
                                AddLangDict("txtWynnGrp", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtWynnGrp", "", "rMthEndExpenseTran"));
                                AddLangDict("txtCommonGrp", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCommonGrp", "", "rMthEndExpenseTran"));

                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCodeIn", Value = pAgentCodeIns, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pFrmDate", Value = _rptMthEndExpenseDtlLst.FirstOrDefault().wFrmDate.Value.ToString(ConstantString.STR_DATE), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pToDate", Value = _rptMthEndExpenseDtlLst.FirstOrDefault().wToDate.Value.ToString(ConstantString.STR_DATE), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLineGrp", Value = pLineGrp, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = _AgentCode_Display, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = _wCName, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() {
                                    Key = "pPrtDateTime",
                                    Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE),
                                    PromptUser = false
                                });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLocationName", Value = _info.GetMCompanyLocationCNameByLocationGrp(_tmpLocGrp), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurrCode", Value = _info.GetCurrCodeLocationGrp(_tmpLocGrp), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pUpdByCName", Value = _info.GetVwUsrCName(pUpdBy), PromptUser = false });
                                //_rptMthEndExpenseTran.SetParam(_rptMthEndExpenseLst, new List<GetRptLangResult>(), "HKG");
                                _rptMthEndExpenseTran.SetParam(_rptMthEndExpenseLst, langDict, pLangCode);
                                _rptMthEndExpenseTran.DataSource = _rptMthEndExpenseDtlLst;
                                _rptMthEndExpenseTran.Run(false);
                                rptSalarySummary.Document.Pages.AddRange(_rptMthEndExpenseTran.Document.Pages);
                            } else {
                                string _payExpense = string.Empty;
                                string _sharePoint = string.Empty;
                                string _nonSharePoint = string.Empty;
                                if (_rptMthEndExpenseLst2.FirstOrDefault().wLocationGrp == "mac01") {
                                    _payExpense = Lang.txtMthEndExpense + _rptMthEndExpenseLst2.FirstOrDefault().wTtlPayExpense.ToString(ConstantString.STR_AMT_FORMAT);
                                    _sharePoint = Lang.txtMthEndShare + _rptMthEndExpenseLst2.FirstOrDefault().wBalPointShare.Value.ToString(ConstantString.STR_AMT_FORMAT);
                                    _nonSharePoint = Lang.txtMthEndNonShare + _rptMthEndExpenseLst2.FirstOrDefault().wBalPointNonShare.Value.ToString(ConstantString.STR_AMT_FORMAT);
                                } else {
                                    _payExpense = Lang.txtMthEndExpense + _rptMthEndExpenseLst2.FirstOrDefault().wTtlPayExpense.ToString(ConstantString.STR_AMT_FORMAT);
                                    _sharePoint = Lang.txtMthEndForeignShare + _rptMthEndExpenseLst2.FirstOrDefault().wBalPointShare.Value.ToString(ConstantString.STR_AMT_FORMAT);
                                }
                                AtRptMthEndExpenseTran2 _rptMthEndExpenseTran = new AtRptMthEndExpenseTran2();

                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCodeIn", Value = pAgentCodeIns, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pFrmDate", Value = _rptMthEndExpenseDtlLst.FirstOrDefault().wFrmDate.Value.ToString(ConstantString.STR_DATE), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pToDate", Value = _rptMthEndExpenseDtlLst.FirstOrDefault().wToDate.Value.ToString(ConstantString.STR_DATE), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLineGrp", Value = pLineGrp, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = _AgentCode_Display, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = _wCName, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() {
                                    Key = "pPrtDateTime",
                                    Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE),
                                    PromptUser = false
                                });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLocationName", Value = _info.GetMCompanyLocationCNameByLocationGrp(_tmpLocGrp), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurrCode", Value = _info.GetCurrCodeLocationGrp(_tmpLocGrp), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pUpdByCName", Value = _info.GetVwUsrCName(pUpdBy), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPayExpense", Value = _payExpense, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pBalShare", Value = _sharePoint, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pBalNonShare", Value = _nonSharePoint, PromptUser = false });
                                _rptMthEndExpenseTran.SetParam(_rptMthEndExpenseLst2);
                                _rptMthEndExpenseTran.DataSource = _rptMthEndExpenseDtlLst;
                                _rptMthEndExpenseTran.Run(false);
                                rptSalarySummary.Document.Pages.AddRange(_rptMthEndExpenseTran.Document.Pages);
                            }
                        }
                    }
                }
                //*****************************************************************************

                return ExportPDF(rptSalarySummary.Document);
            } else {
                if (pKioskType == "Y")
                    return PrintKioskNotRecord();
                else
                    return PrintNotRecord();
            }
        }

        private byte[] ExportAtRptSalarySummary_V2() {
            string pLocationGrp = "";
            string pTryRunMode = "";
            string pIsIncludeSummaryDownDtl = "Y";
            string pIsIncludeFoodDrinkBF = "Y";
            string pIsIncludeMarkerRpt = "Y";
            string pIsIncludeExpenseBF = "Y";
            string pIsIncludeMthEndExpense = "Y";
            string pLocationGrpDtl = "";

            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pAgentCodeIns"] is string) pAgentCodeIns = __valCollect["pAgentCodeIns"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pUpdBy"] is string) pUpdBy = __valCollect["pUpdBy"].ToString();
            if (__valCollect["pWatermark"] is string) pWatermark = __valCollect["pWatermark"].ToString();
            if (__valCollect["pKioskType"] is string) pKioskType = __valCollect["pKioskType"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pTryRunMode"] is string) pTryRunMode = __valCollect["pTryRunMode"].ToString();
            if (__valCollect["pIsIncludeSummaryDownDtl"] is string) pIsIncludeSummaryDownDtl = __valCollect["pIsIncludeSummaryDownDtl"].ToString();
            if (__valCollect["pIsIncludeFoodDrinkBF"] is string) pIsIncludeFoodDrinkBF = __valCollect["pIsIncludeFoodDrinkBF"].ToString();
            if (__valCollect["pIsIncludeMarkerRpt"] is string) pIsIncludeMarkerRpt = __valCollect["pIsIncludeMarkerRpt"].ToString();
            if (__valCollect["pIsIncludeExpenseBF"] is string) pIsIncludeExpenseBF = __valCollect["pIsIncludeExpenseBF"].ToString();
            if (__valCollect["pIsIncludeMthEndExpense"] is string) pIsIncludeMthEndExpense = __valCollect["pIsIncludeMthEndExpense"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pLocationGrpDtl"] is string) pLocationGrpDtl = __valCollect["pLocationGrpDtl"].ToString();

            //pCompNo = 10;
            //pYearMth = "201206";
            //pAgentCodeIns = "1000000158";
            //mCompany _comp = _info.GetMCompany().Where(q => q.wCompNo == pCompNo).FirstOrDefault();
            var _comp = _info.GetCompany(pCompNo);

            Int64 _updBy = -1;
            if (!Int64.TryParse(pUpdBy, out _updBy))
                _updBy = -1;
            List<GetCountryListResult> _locGrpAllLst = _info.GetCountryList();
            List<GetCountryForReportResult> _locGrpLst = _info.GetCountryForReport("").ToList();
            pLangCode = String.IsNullOrEmpty(pLangCode) ? "zh-TW" : pLangCode;

            var _usr = (_updBy > 0) ? _info.GetMUsrById(_updBy) : null;

            AtRptSalarySummary_V2 rptSalarySummary = new AtRptSalarySummary_V2();

            List<GetRptMthEnd_V2Result> _monthEndLst = _info.GetMthEndRptHeader_V2(0, string.Empty, pYearMth, pAgentCodeIns, pLineGrp, "N", pLocationGrp, pTryRunMode).Where(q => q.wCompNo != 30 && q.wCompNo != 35).ToList();

            //List<spqGetCounterRollInfoResult> _RollDataLst = _info.GetCounterRollInfo(pCompNo, bCageCodeIn, pDate, pShift, pLineGrp).Distinct(new RollInfoComparer()).OrderBy(x => x.rAgentCode).ToList();
            List<GetRptMthEnd_V2Result> _monthEndDtlLst = _info.GetMthEndRptDetail_V2(0, string.Empty, pYearMth, pAgentCodeIns, pLineGrp, "N", pLocationGrp, pTryRunMode).OrderBy(q => q.wSettleLevel).ThenBy(q => q.wDnAgentCode).ThenBy(q => q.wCompNo).ToList();

            // 人民幣俾** (no use, now will sum all Rolling per agent)
            //_monthEndDtlLst.ForEach(delegate(spqGetMthEndRpt_V2Result row) {
            //    row.wAgentCName = row.wAgentCName + (row.wCurrCode.ToUpper() == "RMB" ? "*" : "");
            //});

            if (_monthEndLst.Count() > 0 || _monthEndDtlLst.Count() > 0) {

                //__langList = _info.GetRptLang(pLangCode, "rSalarySummary");
                // Muti-Lang
                List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, "rSalarySummary");
                langDict = new Dictionary<string, string>();
                AddLangDict("txtTitleName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitleName", "", "rSalarySummary"));
                AddLangDict("txtNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNo", "", "rSalarySummary"));
                AddLangDict("txtFullName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtFullName", "", "rSalarySummary"));
                AddLangDict("txtPrintLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintLocation", "", "rSalarySummary"));
                AddLangDict("txtClubName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtClubName", "", "rSalarySummary"));
                AddLangDict("txtUpdBy", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUpdBy", "", "rSalarySummary"));
                AddLangDict("txtPrintDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintDate", "", "rSalarySummary"));
                AddLangDict("txtRollC", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRollC", "", "rSalarySummary"));
                AddLangDict("txtC_Comm", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtC_Comm", "", "rSalarySummary"));
                AddLangDict("txtRollS", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRollS", "", "rSalarySummary"));
                AddLangDict("txtS_Comm", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtS_Comm", "", "rSalarySummary"));
                AddLangDict("txtRollI", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRollI", "", "rSalarySummary"));
                AddLangDict("txtI_Comm", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtI_Comm", "", "rSalarySummary"));
                AddLangDict("txtRollDn", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRollDn", "", "rSalarySummary"));
                AddLangDict("txtDiffIncome", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDiffIncome", "", "rSalarySummary"));
                AddLangDict("txtAvailDrink", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAvailDrink", "", "rSalarySummary"));
                AddLangDict("txtBFDrink", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBFDrink", "", "rSalarySummary"));
                AddLangDict("txtExpense", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtExpense", "", "rSalarySummary"));
                AddLangDict("txtCardExpense", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCardExpense", "", "rSalarySummary"));
                AddLangDict("txtDrinkBal", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDrinkBal", "", "rSalarySummary"));
                AddLangDict("txtTotal", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotal", "", "rSalarySummary"));
                AddLangDict("txtAgentTotalRolling", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentTotalRolling", "", "rSalarySummary"));
                AddLangDict("txtLineTotalRolling", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLineTotalRolling", "", "rSalarySummary"));
                AddLangDict("txtAccExp", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccExp", "", "rSalarySummary"));
                AddLangDict("txtAccOverdueInterest", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccOverdueInterest", "", "rSalarySummary"));
                AddLangDict("txtCommDeductExp", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCommDeductExp", "", "rSalarySummary"));
                AddLangDict("txtCommDeductExpireInt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCommDeductExpireInt", "", "rSalarySummary"));
                AddLangDict("txtAccDrinkOverUse", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccDrinkOverUse", "", "rSalarySummary"));
                AddLangDict("txtDrinkToCash", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDrinkToCash", "", "rSalarySummary"));
                AddLangDict("txtBalance", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBalance", "", "rSalarySummary"));
                AddLangDict("txtBalance", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBalance", "", "rSalarySummary"));
                AddLangDict("txtCustomerSignature", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCustomerSignature", "", "rSalarySummary"));
                AddLangDict("txtReceivable", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtReceivable", "", "rSalarySummary"));
                AddLangDict("txtPayable", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPayable", "", "rSalarySummary"));


                // **********************************************************************************************************************
                // First Page
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = pYearMth.Substring(0, 4), PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = pYearMth.Substring(4, 2), PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = _monthEndLst.FirstOrDefault().wAgentCode, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pShareGrp", Value = _monthEndLst.FirstOrDefault().wShareGrp, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = _monthEndLst.FirstOrDefault().wAgentCName, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompCName", Value = (_comp != null ? _comp.wCName : ""), PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pUpdByCName", Value = (_usr != null ? _usr.wCName : ""), PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });

                if (_monthEndLst.Count() > 0) {
                    foreach (var item in _monthEndLst) {
                        item.wC_Roll = item.wC_Roll == 0 ? null : item.wC_Roll / 10000;
                        item.wS_Roll = item.wS_Roll == 0 ? null : item.wS_Roll / 10000;
                        item.wI_Roll = item.wI_Roll == 0 ? null : item.wI_Roll / 10000;
                        item.wCI_Roll = item.wCI_Roll == 0 ? null : item.wCI_Roll / 10000;
                        item.wTOTIOU_Roll = item.wTOTIOU_Roll == 0 ? null : item.wTOTIOU_Roll / 10000;
                        item.wDOWN_Roll = item.wDOWN_Roll == 0 ? null : item.wDOWN_Roll / 10000;
                        item.wCurTotExp = item.wCurTotExp == 0 ? null : -1 * item.wCurTotExp;
                        item.wCurTotExp_Card = item.wCurTotExp_Card == 0 ? null : -1 * item.wCurTotExp_Card;
                        item.wExpRemain = item.wExpRemain == 0 ? null : -1 * item.wExpRemain;
                        item.wPenaltyDeduct = item.wPenaltyDeduct == 0 ? null : -1 * item.wPenaltyDeduct;
                        item.wBFExpDeduct = item.wBFExpDeduct == 0 ? null : -1 * item.wBFExpDeduct;
                    }
                }

                if (_monthEndDtlLst.Count() > 0) {
                    foreach (var item in _monthEndDtlLst) {
                        item.wC_Roll = item.wC_Roll == 0 ? null : item.wC_Roll / 10000;
                        item.wS_Roll = item.wS_Roll == 0 ? null : item.wS_Roll / 10000;
                        item.wI_Roll = item.wI_Roll == 0 ? null : item.wI_Roll / 10000;
                        item.wCI_Roll = item.wCI_Roll == 0 ? null : item.wCI_Roll / 10000;
                        item.wTOTIOU_Roll = item.wTOTIOU_Roll == 0 ? null : item.wTOTIOU_Roll / 10000;
                        item.wDOWN_Roll = item.wDOWN_Roll == 0 ? null : item.wDOWN_Roll / 10000;
                        item.wCI_CommToComp = item.wCI_CommToComp == 0 ? null : -1 * item.wCI_CommToComp;
                    }
                }

                rptSalarySummary.SetParam(_monthEndLst, langDict, pLangCode);
                rptSalarySummary.DataSource = _monthEndLst;

                //rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = "AA1", PromptUser = false });
                //rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = "周生", PromptUser = false });
                Bitmap _watermark = new Bitmap(1000, 800);
                Graphics _g = Graphics.FromImage(_watermark);
                StringFormat _strFormat = new StringFormat();
                _strFormat.Alignment = StringAlignment.Center;
                _strFormat.LineAlignment = StringAlignment.Center;
                _g.DrawString(pWatermark, new Font("Tahoma", 120), Brushes.LightGray, new RectangleF(0, 0, 1000, 800), _strFormat);
                rotateImage(_watermark, 45);

                if (!string.IsNullOrEmpty(pWatermark)) rptSalarySummary.Watermark = _watermark;
                rptSalarySummary.Run(false);

                // **********************************************************************************************************************
                // Include Summary Downline Detail
                AtRptSalarySummaryDownDtl_V2 rptSalarySummaryDownDtl = new AtRptSalarySummaryDownDtl_V2();
                if (pIsIncludeSummaryDownDtl == "Y") {
                    //List<spqGetCounterRollInfoResult> _RollDataLst = _info.GetCounterRollInfo(pCompNo, bCageCodeIn, pDate, pShift, pLineGrp).Distinct(new RollInfoComparer()).OrderBy(x => x.rAgentCode).ToList();
                    var _downDtlList = (from record in _monthEndDtlLst
                                        group record by new { record.wLocationGrp, record.wCurrCode, record.wSettleLevel, record.wDnAgentCode_Display } into temp
                                        select new GetRptMthEnd_V2Result() {
                                            wLocationGrp = temp.FirstOrDefault().wLocationGrp,
                                            wCurrCode = temp.FirstOrDefault().wCurrCode,
                                            wDnAgentCName = temp.FirstOrDefault().wDnAgentCName,
                                            wDnAgentCodeIn = temp.FirstOrDefault().wDnAgentCodeIn,
                                            wDnAgentCode = temp.FirstOrDefault().wDnAgentCode,
                                            wSettleLevel = temp.FirstOrDefault().wSettleLevel,
                                            wC_Roll = temp.Sum(s => s.wC_Roll),
                                            wS_Roll = temp.Sum(s => s.wS_Roll),
                                            wI_Roll = temp.Sum(s => s.wI_Roll),
                                            wCI_Roll = temp.Sum(s => s.wCI_Roll),
                                            //wAllRoll = temp.Sum(s => s.wAllRoll),
                                            wC_Comm = temp.Sum(s => s.wC_Comm),
                                            wS_Comm = temp.Sum(s => s.wS_Comm),
                                            wI_Comm = temp.Sum(s => s.wI_Comm),
                                            wCI_Comm = temp.Sum(s => s.wCI_Comm),
                                            wAllComm = temp.Sum(s => s.wC_Comm + s.wS_Comm + s.wI_Comm + s.wCI_Comm), //wC_Comm+wS_Comm+wI_Comm+wCI_Comm
                                            wC_Drink = temp.Sum(s => s.wC_Drink),
                                            wS_Drink = temp.Sum(s => s.wS_Drink),
                                            wI_Drink = temp.Sum(s => s.wI_Drink),
                                            wCI_Drink = temp.Sum(s => s.wCI_Drink),
                                            wTOTIOU_Roll = temp.Sum(s => s.wTOTIOU_Roll),
                                            wTOTIOU_Comm = temp.Sum(s => s.wTOTIOU_Comm),
                                            wTOTIOU_Drink = temp.Sum(s => s.wTOTIOU_Drink),
                                            wCI_CommToComp = temp.Sum(s => s.wCI_CommToComp),
                                            //wAllDrink = temp.Sum(s => s.wAllDrink),
                                            //wSettleLevel = temp.Sum(s => s.wSettleLevel)
                                        }).OrderBy(o => o.wLocationGrp).ThenBy(o => o.wCurrCode).ThenBy(o => o.wSettleLevel).ToList();

                    // MultiLang                   
                    //__langList = _info.GetRptLang(pLangCode, "rSalarySummaryDnDtl");
                    _langLst = _info.GetRptLang(pLangCode, "rSalarySummaryDnDtl");
                    langDict = new Dictionary<string, string>();
                    AddLangDict("txtAgent", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgent", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtFullName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtFullName", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtRollC", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRollC", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtRollS", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRollS", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtRollI", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRollI", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtAccRolling", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccRolling", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtC_Comm", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtC_Comm", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtS_Comm", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtS_Comm", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtI_Comm", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtI_Comm", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtCI_Comm", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCI_Comm", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtTotalComm", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotalComm", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtC_Drink", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtC_Drink", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtS_Drink", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtS_Drink", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtI_Drink", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtI_Drink", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtTotalDrink", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotalDrink", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtPage", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPage", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtTotal", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotal", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtGrandTotal", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtGrandTotal", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtTitleName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitleName", " ", "rSalarySummaryDnDtl"));


                    //rptSalarySummaryDownDtl.SetParam(_monthEndDtlLst);
                    rptSalarySummaryDownDtl.SetLang(pYearMth, pLangCode, langDict);
                    rptSalarySummaryDownDtl.SetRegion(_locGrpAllLst.ToList());

                    rptSalarySummaryDownDtl.DataSource = _downDtlList;
                    rptSalarySummaryDownDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = pYearMth.Substring(0, 4), PromptUser = false });
                    rptSalarySummaryDownDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = pYearMth.Substring(4, 2), PromptUser = false });
                    rptSalarySummaryDownDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });

                    if (!string.IsNullOrEmpty(pWatermark)) rptSalarySummaryDownDtl.Watermark = _watermark;
                    rptSalarySummaryDownDtl.Run(false);

                    rptSalarySummary.Document.Pages.AddRange(rptSalarySummaryDownDtl.Document.Pages);
                }

                // **********************************************************************************************************************
                //** FoodDrink start
                if (pIsIncludeFoodDrinkBF == "Y") {
                    List<GetRptFoodDrinkBFResult> _lst = new List<GetRptFoodDrinkBFResult>();
                    string pShowReturn = "N";
                    if (pYearMth != "" && pYearMth.Length == 6 && _monthEndLst.Count > 0) {
                        string _year = pYearMth.Substring(0, 4);
                        string _month = pYearMth.Substring(4, 2);
                        DateTime _yearMonthDt = new DateTime(Convert.ToInt32(_year), Convert.ToInt32(_month), 1);
                        _yearMonthDt = _yearMonthDt.AddMonths(1);
                        _year = _yearMonthDt.Year.ToString();
                        _month = _yearMonthDt.Month.ToString("00");

                        _lst = _info.GetFoodDrinkBF(0, "", (_monthEndLst.Where(q => q.wAgentCode != null && q.wAgentCode != "").FirstOrDefault().wAgentCodeIn) ?? "", _year, _month, "",
                                                pShowReturn, "N", pLineGrp, pLocationGrp, "N").ToList<GetRptFoodDrinkBFResult>();
                    }

                    if (_lst.Count > 0) {
                        if (pCompNo == 0)
                            pCompaniesStr = Lang.typeCompAll;
                        //else if (_info.GetMCompany().Where(q => q.wCompNo == pCompNo).Any())
                        //    pCompaniesStr = string.Join(",", _info.GetMCompany().Where(q => q.wCompNo == pCompNo).Select(q => q.wCName).ToArray<string>());
                        else {
                            var comStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                            if (!string.IsNullOrEmpty(comStr)) pCompaniesStr = comStr;
                        }

                        char[] _ALChars = "DEFGHI".ToCharArray();

                        AtRptSalarySummaryFoodDrinkBF_V2 rptSalarySummaryFoodDrinkBF = new AtRptSalarySummaryFoodDrinkBF_V2();

                        // MultiLang                   
                        __langList = _info.GetRptLang(pLangCode, "rFoodDrinkBF").ToList();
                        rptSalarySummaryFoodDrinkBF.SetLang(pYearMth, pLangCode, __langList);
                        rptSalarySummaryFoodDrinkBF.SetRegion(_locGrpAllLst.ToList());
                        rptSalarySummaryFoodDrinkBF.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = pYearMth.Substring(0, 4), PromptUser = false });
                        rptSalarySummaryFoodDrinkBF.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = pYearMth.Substring(4, 2), PromptUser = false });
                        if (!string.IsNullOrEmpty(pWatermark)) rptSalarySummaryFoodDrinkBF.Watermark = _watermark;
                        if (pLineGrp.ToUpper() == "Q") {
                            rptSalarySummaryFoodDrinkBF.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pdesc", Value = "", PromptUser = false });
                        } else {
                            rptSalarySummaryFoodDrinkBF.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pdesc", Value = Lang.txtExpStatement, PromptUser = false });
                        }
                        rptSalarySummaryFoodDrinkBF.DataSource = _lst;

                        rptSalarySummaryFoodDrinkBF.Run(false);
                        rptSalarySummary.Document.Pages.AddRange(rptSalarySummaryFoodDrinkBF.Document.Pages);
                    }
                    //** FoodDrank End
                }

                // **********************************************************************************************************************
                //** Marker Report
                if (pIsIncludeMarkerRpt == "Y") {
                    NameValueCollection _queryString = new NameValueCollection();
                    _queryString.Add("pAgentCodeIn", pAgentCodeIns);
                    //_queryString.Add("pCompanies", string.Join(",", _info.GetMCompany().Where(q => q.wStatus.Equals("A") && q.wLocationGrp == pLocationGrp).Select(q => q.wCompNo).ToArray<int>()));
                    _queryString.Add("pCompanies", string.Join(",", _info.GetRptCompanyList(0, pLocationGrp, "A").Select(q => q.wCompNo).ToArray<int>()));
                    _queryString.Add("pShowAll", "");
                    _queryString.Add("pShowReturn", "N");
                    _queryString.Add("pRefNo", "");
                    _queryString.Add("pSettleDate", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATE));
                    _queryString.Add("pLineGrp", pLineGrp);
                    _queryString.Add("pIOUType", "N");
                    _queryString.Add("pSearchType", "O");
                    _queryString.Add("pShowSubLevel", "Y");
                    _queryString.Add("pShift", "3");
                    _queryString.Add("pShowOverDueOnly", "N");
                    _queryString.Add("pShowLevel", "0");
                    _queryString.Add("pLangCode", pLangCode);

                    var rpt = new AtRptMarkerReport(_queryString);
                    Document _doc = rpt.ExportDoc();
                    if (!_doc.Equals(new Document())) {
                        rptSalarySummary.Document.Pages.AddRange(_doc.Pages);
                    }
                    //** Marker End
                }

                // **********************************************************************************************************************
                //** ExpenseBF_Sum start
                List<GetRptExpenseBF_SumResult> _ExpenseBF_SumLst = new List<GetRptExpenseBF_SumResult>();
                if (pIsIncludeExpenseBF == "Y") {
                    if (pYearMth != "" && pYearMth.Length == 6) {
                        string _year = pYearMth.Substring(0, 4);
                        string _month = pYearMth.Substring(4, 2);
                        DateTime _yearMonthDt = new DateTime(Convert.ToInt32(_year), Convert.ToInt32(_month), 1);
                        //_yearMonthDt = _yearMonthDt.AddMonths(1);
                        _year = _yearMonthDt.Year.ToString();
                        _month = _yearMonthDt.Month.ToString("00");

                        _ExpenseBF_SumLst = _info.GetExpenseBF_Sum(pAgentCodeIns, _year, _month, pLineGrp, pLocationGrp).ToList<GetRptExpenseBF_SumResult>();
                    }

                    if (_ExpenseBF_SumLst.Count > 0) {
                        var _mAgent = _info.GetAgentByCodeIn(pAgentCodeIns).FirstOrDefault();
                        string _AgentCode_Display;
                        string _wCName;

                        _AgentCode_Display = _mAgent.wAgentCode_Display;
                        _wCName = _mAgent.wCName;

                        //__langList = _info.GetRptLang(pLangCode, "rMthEndExpenseTran");

                        AtRptExpenseBF_Sum rptExpenseBF_Sum = new AtRptExpenseBF_Sum();
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCodeIn", Value = pAgentCodeIns, PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = pYearMth.Substring(0, 4), PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = pYearMth.Substring(4, 2), PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLineGrp", Value = pLineGrp, PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pUpAgentCode_Display", Value = _AgentCode_Display, PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pUpCName", Value = _wCName, PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });

                        _langLst = _info.GetRptLang(pLangCode, "rExpenseBFDownLineSum");
                        langDict = new Dictionary<string, string>();
                        AddLangDict("txtTitle", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitle", Lang.typeREXPENSEBFSUMRPT_Report, "rExpenseBFDownLineSum"));    //下線欠前消費報表
                        AddLangDict("txtWarning", Lang.txtWarningExpense);                                                                                             // **下線消費欠款必需由上線承擔
                        AddLangDict("txtYearMth", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtYearMth", Lang.wMontly, "rExpenseBFDownLineSum"));                    //月份:
                        AddLangDict("txtPrtDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrtDate", Lang.txtPrintDate, "rExpenseBFDownLineSum"));                 // 列印日期:
                        AddLangDict("txtPrintedSite", _info.GetRptTranslatedCode(_langLst, pLangCode, "txlblPrintedSite", Lang.txtPrintLocation, "rExpenseBFDownLineSum"));         // 列印地點
                        AddLangDict("txtPage", _info.GetRptTranslatedCode(_langLst, pLangCode, "lblPage", Lang.wPrtPage, "rExpenseBFDownLineSum"));                         //頁數:
                        AddLangDict("txtAgentCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "lblAgentCode", Lang.txtAgentCode, "rExpenseBFDownLineSum"));           // 戶口
                        AddLangDict("txtAgentName", _info.GetRptTranslatedCode(_langLst, pLangCode, "lblAgentName", Lang.txtAgentName, "rExpenseBFDownLineSum"));           //名稱
                        AddLangDict("txtCurrCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "lblCurrCode", Lang.wCurrCode, "rExpenseBFDownLineSum"));                // 貨幣
                        AddLangDict("txtInAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "lblInAmt", Lang.txtBFExpenseWithDnAgent, "rExpenseBFDownLineSum"));        // 欠前消費(包下線)
                        AddLangDict("txtTotSetAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "lblTotSetAmt", Lang.txtShowSettle, "rExpenseBFDownLineSum"));              //已歸還
                        AddLangDict("txtCurBalAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "lblCurBalAmt", Lang.wCurExpRemain, "rExpenseBFDownLineSum"));          // 當月新增欠費
                        AddLangDict("txtBalAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "lblBalAmt", Lang.wTotExpRemain, "rExpenseBFDownLineSum"));                // 欠費總數
                        AddLangDict("txtExpYearMth", _info.GetRptTranslatedCode(_langLst, pLangCode, "lblExpYearMth", Lang.wBFExpByMth, "rExpenseBFDownLineSum"));          // 欠費月份
                        AddLangDict("txtTotBalAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotBalAmt", Lang.txtSum, "rExpenseBFDownLineSum"));                  //總和




                        rptExpenseBF_Sum.DataSource = _ExpenseBF_SumLst;
                        //rptExpenseBF_Sum.SetParam(__langList, pLangCode);
                        rptExpenseBF_Sum.SetParam(langDict, pLangCode);

                        rptExpenseBF_Sum.Run(false);
                        rptSalarySummary.Document.Pages.AddRange(rptExpenseBF_Sum.Document.Pages);
                    }
                    //** ExpenseBF_Sum End
                }

                //** Mth End Expense **********************************************************
                List<GetRptMthEndExpenseDtlResult> _rptMthEndExpenseDtlLocGrpLst = new List<GetRptMthEndExpenseDtlResult>();

                List<GetRptMthEndExpenseDtlResult> _rptMthEndExpenseDtlLst = new List<GetRptMthEndExpenseDtlResult>();
                List<GetRptMthEndExpenseResult> _rptMthEndExpenseLst = new List<GetRptMthEndExpenseResult>();
                List<GetRptMthEndExpense2Result> _rptMthEndExpenseLst2 = new List<GetRptMthEndExpense2Result>();
                string _newMthEndFormat = "N";
                if (_info.GetSysValueByItemCode("IS_ENABLE_NEW_MTHEXPENSE_REPORT") == "Y") {
                    _newMthEndFormat = "Y";
                }

                List<string> _LocationGrpLst = new List<string>();
                string _pLocGrp = string.Empty;

                if (pLocationGrpDtl == string.Empty) {
                    //for Loop location
                    _LocationGrpLst = _locGrpLst.Select(q => q.wLocationGrp).ToList();
                    _pLocGrp = string.Empty;
                } else {
                    _LocationGrpLst.Add(pLocationGrp);
                    _pLocGrp = pLocationGrp;
                }

                if (pIsIncludeMthEndExpense == "Y") {
                    string _year = string.Empty;
                    string _month = string.Empty;

                    if (pYearMth != "" && pYearMth.Length == 6) {
                        _year = pYearMth.Substring(0, 4);
                        _month = pYearMth.Substring(4, 2);
                        DateTime _yearMonthDt = new DateTime(Convert.ToInt32(_year), Convert.ToInt32(_month), 1);
                        //_yearMonthDt = _yearMonthDt.AddMonths(1);
                        _year = _yearMonthDt.Year.ToString();
                        _month = _yearMonthDt.Month.ToString("00");
                        _rptMthEndExpenseDtlLocGrpLst = _info.GetRptMthEndExpenseDtl(_pLocGrp, pAgentCodeIns, _year, _month).ToList<GetRptMthEndExpenseDtlResult>();
                        // 月結綜合版 : looping call
                        //if (_newMthEndFormat != "Y") {
                        //    _rptMthEndExpenseLst = _info.GetRptMthEndExpense(pLocationGrp, pAgentCodeIns, _year, _month, pTryRunMode).ToList<GetRptMthEndExpenseResult>();
                        //}
                        //else {
                        //    _rptMthEndExpenseLst2 = _info.GetRptMthEndExpense2(pLocationGrp, pAgentCodeIns, _year, _month, pTryRunMode).ToList<GetRptMthEndExpense2Result>();
                        //}
                    }

                    if (_rptMthEndExpenseDtlLocGrpLst.Count > 0) {
                        var _mAgent = _info.GetAgentByCodeIn(pAgentCodeIns).FirstOrDefault();
                        string _AgentCode_Display;
                        string _wCName;

                        _AgentCode_Display = _mAgent.wAgentCode_Display;
                        _wCName = _mAgent.wCName;

                        __langList = _info.GetRptLang(pLangCode, "rMthEndExpenseTran").ToList();

                        //戶口消費總結
                        string _txtTitle = _info.GetRptTranslatedCode(__langList, pLangCode, "txtTitle", Lang.typerMthEndExpenseTran_Core, "rMthEndExpenseTran");
                        string _txtPrintDate = _info.GetRptTranslatedCode(__langList, pLangCode, "txtPrintDate", Lang.txtPrintDate);
                        string _txtLocation = _info.GetRptTranslatedCode(__langList, pLangCode, "txtLocation", Lang.txtArea);
                        string _txtCurrCode = _info.GetRptTranslatedCode(__langList, pLangCode, "txtCurrCode", Lang.global_txtCurrency);
                        string _txtDateFrom = _info.GetRptTranslatedCode(__langList, pLangCode, "txtDateFrom", Lang.wDate + Lang.txtFr, "rMthEndExpenseTran");
                        string _txtDateTo = _info.GetRptTranslatedCode(__langList, pLangCode, "txtDateTo", Lang.txtTo, "rMthEndExpenseTran");
                        string _txtAgentCode = _info.GetRptTranslatedCode(__langList, pLangCode, "txtAgentCode", Lang.wAgentCName, "rMthEndExpenseTran");
                        string _txtAgentCName = _info.GetRptTranslatedCode(__langList, pLangCode, "txtAgentCName", Lang.txtAccName, "rMthEndExpenseTran");

                        string _txtTotAmount = _info.GetRptTranslatedCode(__langList, pLangCode, "txtTotAmount", Lang.wAmount, "rMthEndExpenseTran");
                        string _txtTotExpense = _info.GetRptTranslatedCode(__langList, pLangCode, "txtTotExpense", Lang.txtTtl + Lang.mExpense, "rMthEndExpenseTran");
                        string _txtOverSpentRemark = _info.GetRptTranslatedCode(__langList, pLangCode, "txtOverSpentRemark", Lang.txtMsgOverSpentExpRem, "rMthEndExpenseTran");

                        string _txtUpdBy = _info.GetRptTranslatedCode(__langList, pLangCode, "txtUpdBy", Lang.wUpdBy);
                        string _txtPageNo = _info.GetRptTranslatedCode(__langList, pLangCode, "txtPage", Lang.wPrtPage);

                        // Start 月結綜合版 looping
                        foreach (string _tmpLocGrp in _LocationGrpLst) {
                            _rptMthEndExpenseDtlLst = _rptMthEndExpenseDtlLocGrpLst.Where(q => q.wLocationGrp == _tmpLocGrp).ToList();

                            if (_rptMthEndExpenseDtlLst.Count == 0)
                                continue;

                            if (_newMthEndFormat != "Y") {
                                _rptMthEndExpenseLst = _info.GetRptMthEndExpense(_tmpLocGrp, pAgentCodeIns, _year, _month, pTryRunMode).ToList<GetRptMthEndExpenseResult>();
                            } else {
                                _rptMthEndExpenseLst2 = _info.GetRptMthEndExpense2(_tmpLocGrp, pAgentCodeIns, _year, _month, pTryRunMode).ToList<GetRptMthEndExpense2Result>();
                            }

                            if (_newMthEndFormat != "Y") {
                                AtRptMthEndExpenseTran _rptMthEndExpenseTran = new AtRptMthEndExpenseTran();

                                _langLst = _info.GetRptLang(pLangCode, "rMthEndExpenseTran");
                                langDict = new Dictionary<string, string>();
                                AddLangDict("txtTitle", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitle", "", "rMthEndExpenseTran"));
                                AddLangDict("txtDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDate", "", "rMthEndExpenseTran"));                //列印日期: 
                                AddLangDict("txtLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLocation", "", "rMthEndExpenseTran"));        //地區:
                                AddLangDict("txtCurrCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCurrCode", "", "rMthEndExpenseTran"));       //貨幣:
                                AddLangDict("txtDateFrom", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDateFrom", "", "rMthEndExpenseTran"));       //日期 由:
                                AddLangDict("txtDateTo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDateTo", "", "rMthEndExpenseTran"));           //到:
                                AddLangDict("txtAgentCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentCode", "", "rMthEndExpenseTran"));     //戶主:
                                AddLangDict("txtAgentCName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentCName", "", "rMthEndExpenseTran"));   //戶名:

                                AddLangDict("txtDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDate", "", "rMthEndExpenseTran"));           //日期
                                AddLangDict("txtExpGroup", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtExpGroup", "", "rMthEndExpenseTran"));   //類別
                                AddLangDict("txtCageName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCageName", "", "rMthEndExpenseTran"));   //場館
                                AddLangDict("txtExpType", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtExpType", "", "rMthEndExpenseTran"));     //類型
                                AddLangDict("txtRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRemark", "", "rMthEndExpenseTran"));       //備註
                                AddLangDict("txtQty", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtQty", "", "rMthEndExpenseTran"));             //數量
                                AddLangDict("txtPrice", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrice", "", "rMthEndExpenseTran"));         //單價
                                AddLangDict("txtTotAmount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotAmount", "", "rMthEndExpenseTran")); //總額

                                AddLangDict("txtTotAmount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotAmount", "", "rMthEndExpenseTran"));               // "總消費:"
                                AddLangDict("txtOverSpentRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtOverSpentRemark", "", "rMthEndExpenseTran"));   // "* 超額消費會在月息扣除"

                                AddLangDict("txtPage", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPage", "", "rMthEndExpenseTran"));           //"頁數: ";
                                AddLangDict("txtUpdBy", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUpdBy", "", "rMthEndExpenseTran"));           //"經手人:";

                                AddLangDict("txtOverSpentExp", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtOverSpentExp", "", "rMthEndExpenseTran"));
                                AddLangDict("txtExpiredExp", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtExpiredExp", "", "rMthEndExpenseTran"));
                                AddLangDict("txtAmtShouldPaid", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAmtShouldPaid", "", "rMthEndExpenseTran"));
                                AddLangDict("txtBonusPoint", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBonusPoint", "", "rMthEndExpenseTran"));
                                AddLangDict("txtBFBonusPoint", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBFBonusPoint", "", "rMthEndExpenseTran"));
                                AddLangDict("txtBonusPointThisMth", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBonusPointThisMth", "", "rMthEndExpenseTran"));
                                AddLangDict("txtTotBonusPoint", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotBonusPoint", "", "rMthEndExpenseTran"));
                                AddLangDict("txtSumExpense", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSumExpense", "", "rMthEndExpenseTran"));
                                AddLangDict("txtCardExpense", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCardExpense", "", "rMthEndExpenseTran"));
                                AddLangDict("txtTotExpense", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotExpense", "", "rMthEndExpenseTran"));
                                AddLangDict("txtExpBal", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtExpBal", "", "rMthEndExpenseTran"));
                                AddLangDict("txtExpDueDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtExpDueDate", "", "rMthEndExpenseTran"));
                                AddLangDict("txtWynnGrp", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtWynnGrp", "", "rMthEndExpenseTran"));
                                AddLangDict("txtCommonGrp", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCommonGrp", "", "rMthEndExpenseTran"));

                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPromotion", Value = _info.GetRptExpensePromotion(), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCodeIn", Value = pAgentCodeIns, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pFrmDate", Value = _rptMthEndExpenseDtlLst.FirstOrDefault().wFrmDate.Value.ToString(ConstantString.STR_DATE), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pToDate", Value = _rptMthEndExpenseDtlLst.FirstOrDefault().wToDate.Value.ToString(ConstantString.STR_DATE), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLineGrp", Value = pLineGrp, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = _AgentCode_Display, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = _wCName, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() {
                                    Key = "pPrtDateTime",
                                    Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE),
                                    PromptUser = false
                                });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLocationName", Value = _info.GetMCompanyLocationCNameByLocationGrp(_tmpLocGrp), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurrCode", Value = _info.GetCurrCodeLocationGrp(_tmpLocGrp), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pUpdByCName", Value = _info.GetVwUsrCName(pUpdBy), PromptUser = false });

                                //MultiLang
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtTitle", Value = _txtTitle, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtPrintDate", Value = _txtPrintDate, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtLocation", Value = _txtLocation, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtCurrCode", Value = _txtCurrCode, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtDateFrom", Value = _txtDateFrom, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtDateTo", Value = _txtDateTo, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtAgentCode", Value = _txtAgentCode, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtAgentCName", Value = _txtAgentCName, PromptUser = false });

                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtTotAmount", Value = _txtTotAmount, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtTotExpense", Value = _txtTotExpense, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtOverSpentRemark", Value = _txtOverSpentRemark, PromptUser = false });

                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtUpdBy", Value = _txtUpdBy, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtPage", Value = _txtPageNo, PromptUser = false });

                                _rptMthEndExpenseTran.SetParam(_rptMthEndExpenseLst, langDict, pLangCode);
                                _rptMthEndExpenseTran.DataSource = _rptMthEndExpenseDtlLst;
                                _rptMthEndExpenseTran.Run(false);
                                rptSalarySummary.Document.Pages.AddRange(_rptMthEndExpenseTran.Document.Pages);
                            } else {
                                string _payExpense = string.Empty;
                                string _sharePoint = string.Empty;
                                string _nonSharePoint = string.Empty;
                                if (_rptMthEndExpenseLst2.FirstOrDefault().wLocationGrp == "mac01") {
                                    _payExpense = Lang.txtMthEndExpense + _rptMthEndExpenseLst2.FirstOrDefault().wTtlPayExpense.ToString(ConstantString.STR_AMT_FORMAT);
                                    _sharePoint = Lang.txtMthEndShare + _rptMthEndExpenseLst2.FirstOrDefault().wBalPointShare.Value.ToString(ConstantString.STR_AMT_FORMAT);
                                    _nonSharePoint = Lang.txtMthEndNonShare + _rptMthEndExpenseLst2.FirstOrDefault().wBalPointNonShare.Value.ToString(ConstantString.STR_AMT_FORMAT);
                                } else {
                                    _payExpense = Lang.txtMthEndExpense + _rptMthEndExpenseLst2.FirstOrDefault().wTtlPayExpense.ToString(ConstantString.STR_AMT_FORMAT);
                                    _sharePoint = Lang.txtMthEndForeignShare + _rptMthEndExpenseLst2.FirstOrDefault().wBalPointShare.Value.ToString(ConstantString.STR_AMT_FORMAT);
                                }
                                AtRptMthEndExpenseTran2 _rptMthEndExpenseTran = new AtRptMthEndExpenseTran2();

                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCodeIn", Value = pAgentCodeIns, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pFrmDate", Value = _rptMthEndExpenseDtlLst.FirstOrDefault().wFrmDate.Value.ToString(ConstantString.STR_DATE), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pToDate", Value = _rptMthEndExpenseDtlLst.FirstOrDefault().wToDate.Value.ToString(ConstantString.STR_DATE), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLineGrp", Value = pLineGrp, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = _AgentCode_Display, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = _wCName, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() {
                                    Key = "pPrtDateTime",
                                    Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE),
                                    PromptUser = false
                                });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLocationName", Value = _info.GetMCompanyLocationCNameByLocationGrp(_tmpLocGrp), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurrCode", Value = _info.GetCurrCodeLocationGrp(_tmpLocGrp), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pUpdByCName", Value = _info.GetVwUsrCName(pUpdBy), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPayExpense", Value = _payExpense, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pBalShare", Value = _sharePoint, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pBalNonShare", Value = _nonSharePoint, PromptUser = false });
                                _rptMthEndExpenseTran.SetParam(_rptMthEndExpenseLst2);
                                _rptMthEndExpenseTran.DataSource = _rptMthEndExpenseDtlLst;
                                _rptMthEndExpenseTran.Run(false);
                                rptSalarySummary.Document.Pages.AddRange(_rptMthEndExpenseTran.Document.Pages);
                            }
                        }
                    }
                }
                //*****************************************************************************
                /*
                            //** Expense Summary start

                            // Get Expense Trans from CRM

                            WS_CRM.SCCRMAPISoapClient __wsCrm;
                            __wsCrm = new WS_CRM.SCCRMAPISoapClient();
                            string _xmlStr = "";
                            string _crmStatus = "";
                            Rollex.Web.WS_CRM.Result _result;
                            DateTime _inputDate;
                            _inputDate= Convert.ToDateTime(pYearMth.Substring (0,4) +"/"+pYearMth.Substring(4,2)+"/01");
                            List<spqGetCompPeriodResult> _sPeriod = _info.GetCompPeriod(pCompMainNo, pCompNo, _inputDate, "N");
                            if (_sPeriod != null) {
                                pFmDate = (DateTime)_sPeriod.FirstOrDefault().wStartDate;
                                pToDate = (DateTime)_sPeriod.FirstOrDefault().wEndDate;
                                mAgent _mAgent = _info.GetMAgentByCodeIn(pAgentCodeIns).FirstOrDefault();
                                string _AgentCode;
                                _AgentCode = _mAgent.wAgentCode;
                                XElement _post =
                                    new XElement("getExpensesSummary",
                                        new XElement("agentCode", _AgentCode),
                                        new XElement("fromDate", pFmDate.ToString(ConstantString.STR_DATE)),
                                        new XElement("toDate", pToDate.ToString(ConstantString.STR_DATE))
                                    );

                                _xmlStr = _post.ToString();
                                try {
                                    if (!string.IsNullOrEmpty(_xmlStr)) {
                                        _xmlStr = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>" + _xmlStr;
                                        _result = __wsCrm.GetExpensesSummary(_xmlStr);
                                    }
                                }
                                catch (Exception ex) {
                                    SysUtil.WriteEvtLog("error", "ActiveReport-Expensesummary -CRM Error", ex);
                                    _crmStatus = "***" + Lang..tCannotConnect + "CRM System" + "***";
                                }
                            }
                            List<spqGetMthEndExpenseListResult> _Expense_SumLst = new List<spqGetMthEndExpenseListResult>();
                            if (pYearMth != "" && pYearMth.Length == 6) {
                                _Expense_SumLst = _info.GetMthEndExpenseList(0, pYearMth , pAgentCodeIns, "", "").ToList<spqGetMthEndExpenseListResult>();
                            }

                            if (_Expense_SumLst.Count > 0) {
                                mAgent _mAgent = _info.GetMAgentByCodeIn(pAgentCodeIns).FirstOrDefault();
                                string _AgentCode_Display;
                                string _wCName;
                                _AgentCode_Display = _mAgent.wAgentCode_Display;
                                _wCName = _mAgent.wCName;

                                AtRptSalarySummaryExpense rptSalarySummaryExpense = new AtRptSalarySummaryExpense();
                                rptSalarySummaryExpense.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });
                                rptSalarySummaryExpense.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = pYearMth.Substring(0, 4), PromptUser = false });
                                rptSalarySummaryExpense.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = pYearMth.Substring(4, 2), PromptUser = false });
                                rptSalarySummaryExpense.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCRMStatus", Value = _crmStatus, PromptUser = false });
                                rptSalarySummaryExpense.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
                                rptSalarySummaryExpense.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });

                                rptSalarySummaryExpense.DataSource = _Expense_SumLst;
                                rptSalarySummaryExpense.Run(false);
                                rptSalarySummary.Document.Pages.AddRange(rptSalarySummaryExpense.Document.Pages);
                            }

                            //** Expense Summary End

                     */

                return ExportPDF(rptSalarySummary.Document);
            } else {
                if (pKioskType == "Y")
                    return PrintKioskNotRecord();
                else
                    return PrintNotRecord();
            }
        }

        private byte[] ExportAtRptSalarySummary_V2_Foreign() {
            string pLocationGrp = "";
            string pTryRunMode = "";
            string pIsIncludeSummaryDownDtl = "Y";
            string pIsIncludeFoodDrinkBF = "Y";
            string pIsIncludeMarkerRpt = "Y";
            string pIsIncludeExpenseBF = "Y";
            string pIsIncludeMthEndExpense = "Y";
            string pLocationGrpDtl = "";

            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pAgentCodeIns"] is string) pAgentCodeIns = __valCollect["pAgentCodeIns"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pUpdBy"] is string) pUpdBy = __valCollect["pUpdBy"].ToString();
            if (__valCollect["pWatermark"] is string) pWatermark = __valCollect["pWatermark"].ToString();
            if (__valCollect["pKioskType"] is string) pKioskType = __valCollect["pKioskType"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pTryRunMode"] is string) pTryRunMode = __valCollect["pTryRunMode"].ToString();
            if (__valCollect["pIsIncludeSummaryDownDtl"] is string) pIsIncludeSummaryDownDtl = __valCollect["pIsIncludeSummaryDownDtl"].ToString();
            if (__valCollect["pIsIncludeFoodDrinkBF"] is string) pIsIncludeFoodDrinkBF = __valCollect["pIsIncludeFoodDrinkBF"].ToString();
            if (__valCollect["pIsIncludeMarkerRpt"] is string) pIsIncludeMarkerRpt = __valCollect["pIsIncludeMarkerRpt"].ToString();
            if (__valCollect["pIsIncludeExpenseBF"] is string) pIsIncludeExpenseBF = __valCollect["pIsIncludeExpenseBF"].ToString();
            if (__valCollect["pIsIncludeMthEndExpense"] is string) pIsIncludeMthEndExpense = __valCollect["pIsIncludeMthEndExpense"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pLocationGrpDtl"] is string) pLocationGrpDtl = __valCollect["pLocationGrpDtl"].ToString();

            //pCompNo = 10;
            //pYearMth = "201206";
            //pAgentCodeIns = "1000000158";
            //mCompany _comp = _info.GetMCompany().Where(q => q.wCompNo == pCompNo).FirstOrDefault();
            var _comp = _info.GetRptCompanyList(pCompNo).FirstOrDefault();

            Int64 _updBy = -1;
            if (!Int64.TryParse(pUpdBy, out _updBy))
                _updBy = -1;

            var _usr = (_updBy > 0) ? _info.GetMUsrById(_updBy) : null;

            AtRptSalarySummary_V2_Foreign rptSalarySummary = new AtRptSalarySummary_V2_Foreign();

            List<GetRptMthEnd_V2Result> _monthEndLst = _info.GetMthEndRptHeader_V2(0, string.Empty, pYearMth, pAgentCodeIns, pLineGrp, "N", pLocationGrp, pTryRunMode).Where(q => q.wCompNo != 30 && q.wCompNo != 35).ToList();
            List<GetCountryForReportResult> _locGrpLst = _info.GetCountryForReport("").ToList();
            List<GetCountryListResult> _locGrpAllLst = _info.GetCountryList();
            //
            string pSettleFxRateRemark = "";
            List<GetSettleTranDtlFxRateResult> _settleDtlFxRateLst = null;
            GetRptMthEnd_V2Result _rec = _monthEndLst.FirstOrDefault();
            if (_monthEndLst.Count() > 0) {
                _settleDtlFxRateLst = _info.GetSettleTranDtlFxRate(_rec.wAgentCodeIn, pLocationGrp, _rec.wSettleTranNo)
                                                .OrderBy(q => q.wToCurrCode).ThenBy(q => q.wFrCurrCode).ToList();
                foreach (var item in _settleDtlFxRateLst) {
                    pSettleFxRateRemark = pSettleFxRateRemark + item.wFrCurrCName + Lang.txtExchangeSimple + item.wToCurrCName + ": " +
                                                Convert.ToDecimal(item.wFxRate).ToString(ConstantString.STR_AMT_FORMAT) + Environment.NewLine;
                }

                pSettleFxRateRemark = pSettleFxRateRemark + Lang.txtExpenseFxRate + ": " + Convert.ToDecimal(_rec.wGlobalPointFxRateToLocal).ToString(ConstantString.STR_AMT_FORMAT) + Environment.NewLine +
                        ((_rec.wGlobalPointUse_InHKD_Real != 0) ? Lang.txtPointUse_InHKD_Real + ": " + Convert.ToDecimal(_rec.wGlobalPointUse_InHKD_Real).ToString(ConstantString.STR_AMT_FORMAT) : "");
            }
            //


            //List<spqGetCounterRollInfoResult> _RollDataLst = _info.GetCounterRollInfo(pCompNo, bCageCodeIn, pDate, pShift, pLineGrp).Distinct(new RollInfoComparer()).OrderBy(x => x.rAgentCode).ToList();
            List<GetRptMthEnd_V2Result> _monthEndDtlLst = _info.GetMthEndRptDetail_V2(0, string.Empty, pYearMth, pAgentCodeIns, pLineGrp, "N", pLocationGrp, pTryRunMode).OrderBy(q => q.wSettleLevel).ThenBy(q => q.wDnAgentCode).ThenBy(q => q.wCompNo).ToList();

            // 人民幣俾** (no use, now will sum all Rolling per agent)
            //_monthEndDtlLst.ForEach(delegate(spqGetMthEndRpt_V2Result row) {
            //    row.wAgentCName = row.wAgentCName + (row.wCurrCode.ToUpper() == "RMB" ? "*" : "");
            //});
            decimal _sBase = 10000;
            List<GetMthEndRptForeignRolling_V2Result> _monthEndRoll = _info.GetMthEndRptForeignRolling_V2(pYearMth, pAgentCodeIns, pLocationGrp);
            string _currC_Roll = "";
            string _currS_Roll = "";
            string _currI_Roll = "";
            string _currDn_Roll = "";
            if (_monthEndRoll.Where(q => q.wAgentCodeIn == pAgentCodeIns && q.wRollTypeCode == "C").Count() > 0) {
                foreach (var item in _monthEndRoll.Where(q => q.wAgentCodeIn == pAgentCodeIns && q.wRollTypeCode == "C" && q.wRollRatio > 0).OrderBy(q => q.wCurrCode)) {
                    if (Convert.ToDecimal(item.wRollRatio / _sBase) > 9999) {
                        _currC_Roll = _currC_Roll + item.wCurrCode + ": " + Convert.ToDecimal(item.wRollRatio / _sBase).ToString("###億####.#萬;-###億####.#萬") + Environment.NewLine;
                    } else {
                        _currC_Roll = _currC_Roll + item.wCurrCode + ": " + Convert.ToDecimal(item.wRollRatio / _sBase).ToString("#,###.#萬;-#,###.#萬") + Environment.NewLine;
                    }
                }
            }

            if (_monthEndRoll.Where(q => q.wAgentCodeIn == pAgentCodeIns && q.wRollTypeCode == "S").Count() > 0) {
                foreach (var item in _monthEndRoll.Where(q => q.wAgentCodeIn == pAgentCodeIns && q.wRollTypeCode == "S" && q.wRollRatio > 0).OrderBy(q => q.wCurrCode)) {
                    if (Convert.ToDecimal(item.wRollRatio / _sBase) > 9999) {
                        _currS_Roll = _currS_Roll + item.wCurrCode + ": " + Convert.ToDecimal(item.wRollRatio / _sBase).ToString("###億####.#萬;-###億####.#萬") + Environment.NewLine;
                    } else {
                        _currS_Roll = _currS_Roll + item.wCurrCode + ": " + Convert.ToDecimal(item.wRollRatio / _sBase).ToString("#,###.#萬;-#,###.#萬") + Environment.NewLine;
                    }
                }
            }

            if (_monthEndRoll.Where(q => q.wAgentCodeIn == pAgentCodeIns && q.wRollTypeCode == "I").Count() > 0) {
                foreach (var item in _monthEndRoll.Where(q => q.wAgentCodeIn == pAgentCodeIns && q.wRollTypeCode == "I" && q.wRollRatio > 0).OrderBy(q => q.wCurrCode)) {
                    if (Convert.ToDecimal(item.wRollRatio / _sBase) > 9999) {
                        _currI_Roll = _currI_Roll + item.wCurrCode + ": " + Convert.ToDecimal(item.wRollRatio / _sBase).ToString("###億####.#萬;-###億####.#萬") + Environment.NewLine;
                    } else {
                        _currI_Roll = _currI_Roll + item.wCurrCode + ": " + Convert.ToDecimal(item.wRollRatio / _sBase).ToString("#,###.#萬;-#,###.#萬") + Environment.NewLine;
                    }
                }
            }

            if (_monthEndRoll.Where(q => q.wAgentCodeIn != pAgentCodeIns).Count() > 0) {
                foreach (var item in _monthEndRoll.Where(q => q.wAgentCodeIn != pAgentCodeIns).OrderBy(q => q.wCurrCode).GroupBy(x => x.wCurrCode).Select(x => new { group = x.Key }).ToList()) {
                    if (Convert.ToDecimal(_monthEndRoll.Where(q => q.wAgentCodeIn != pAgentCodeIns && q.wCurrCode == item.group).Sum(q => q.wRollRatio)) > 0) {
                        if (Convert.ToDecimal(_monthEndRoll.Where(q => q.wAgentCodeIn != pAgentCodeIns && q.wCurrCode == item.group).Sum(q => q.wRollRatio) / _sBase) > 9999) {
                            _currDn_Roll = _currDn_Roll + item.group + ": " + Convert.ToDecimal(_monthEndRoll.Where(q => q.wAgentCodeIn != pAgentCodeIns && q.wCurrCode == item.group).Sum(q => q.wRollRatio) / _sBase).ToString("###億####.#萬;-###億####.#萬") + Environment.NewLine;
                        } else {
                            _currDn_Roll = _currDn_Roll + item.group + ": " + Convert.ToDecimal(_monthEndRoll.Where(q => q.wAgentCodeIn != pAgentCodeIns && q.wCurrCode == item.group).Sum(q => q.wRollRatio) / _sBase).ToString("#,###.#萬;-#,###.#萬") + Environment.NewLine;
                        }
                    }
                }
            }

            __langList = _info.GetRptLang(pLangCode, "rSalarySummary").ToList();

            if (_monthEndLst.Count() > 0 || _monthEndDtlLst.Count() > 0) {
                string pLocationName = _info.GetMCompanyLocationCNameByLocationGrp(pLocationGrp);
                string pCurrCode = _info.GetCurrCodeLocationGrp(pLocationGrp);
                string pCurrCodeName = _info.GetCurrencyCName(pCurrCode);
                string pCurrCodeHKDName = _info.GetCurrencyCName("HKD");
                string pCurrCodeRMBName = _info.GetCurrencyCName("RMB");
                string pCurrCodeSettleName = pCurrCodeName;
                string pExpenseRemark = Lang.txtOrgExpenseIs + pCurrCodeName + "$" + _monthEndLst.Sum(p => (decimal)p.wCurTotExp_Org).ToString("#,###.0;-#,###.0");
                string pOrgExpenseRemark = Lang.txtExpenseIs + pCurrCodeName + "$" + _monthEndLst.Sum(p => (decimal)p.wCurTotExp).ToString("#,###.0;-#,###.0");
                string pExpenseFxRateRemark = "";
                string pCommissionCutoff = "";
                string pCommissionCutoffPaid = "";
                string pCommissionCutoffOrg = "";

                string pCommissionRemark = "";
                List<GetSettleTranDtlSumResult> _commissionAll = _info.GetSettleTranDtlSum(pYearMth, "", pAgentCodeIns, pLocationGrp, pLineGrp, pTryRunMode, "").ToList();
                if (_monthEndLst.FirstOrDefault().wCommissionCutoffHKD != null) {
                    List<GetSettleTranDtlSumResult> _commission = _commissionAll.Where(q => q.wTranType == "H_Org").ToList();
                    if (_commission.Any()) {
                        //_commissionCurrCode = Lang.txtCommission_Curr + Environment.NewLine;
                        foreach (var item in _commission.OrderBy(q => q.wCurrCode).GroupBy(x => x.wCurrCode).Select(x => new { group = x.Key }).ToList()) {
                            pCommissionCutoffOrg = pCommissionCutoffOrg + _info.GetCurrencyCName(item.group) + ": $" + (_commission.Where(q => q.wCurrCode == item.group).Sum(q => q.wComm)).ToString("#,###.0;-#,###.0") + Environment.NewLine;
                        }
                    }
                    //    if (_monthEndLst.Where(q => q.wSettleCurrCode.ToUpper() == "RMB").Count() > 0) {
                    //        decimal _fxRateRMB = _monthEndLst.FirstOrDefault().wFxRateRMB == null ? 1 : (decimal)_monthEndLst.FirstOrDefault().wFxRateRMB;
                    //        decimal _fxRateHKD = _monthEndLst.FirstOrDefault().wFxRateHKD == null ? 1 : (decimal)_monthEndLst.FirstOrDefault().wFxRateHKD;
                    //        decimal _fxRateExpense = _monthEndLst.FirstOrDefault().wCurTotExpFxRate == null ? 1 : (decimal)_monthEndLst.FirstOrDefault().wCurTotExpFxRate;
                    //        pCommissionRemark = Lang..txtCommCalc + pCurrCodeName + " X " + pCurrCodeRMBName + " X " + pCurrCodeHKDName + " ( 1 X " + _fxRateRMB.ToString(ConstantString.STR_AMT_FORMAT) + " X " + _fxRateHKD.ToString(ConstantString.STR_AMT_FORMAT) + ")";

                    //        pExpenseFxRateRemark = Lang..txtFxRateIs + pCurrCodeName + " X " + pCurrCodeSettleName + " ( 1 X " + _fxRateExpense.ToString(ConstantString.STR_AMT_FORMAT) + ")";
                    //        pCommissionCutoff = pCurrCodeHKDName + "$" + _monthEndLst.Sum(p => (decimal)p.wCommissionCutoffHKD).ToString("#,###.0;-#,###.0") + "(" + pCurrCodeName + "$" + _monthEndLst.Sum(p => (decimal)p.wCommissionCutoff).ToString("#,###.0;-#,###.0") + ")";
                    //    }
                    //    else if (_monthEndLst.Where(q => q.wSettleCurrCode.ToUpper() == "HKD").Count() > 0) {
                    //        decimal _fxRateHKD = _monthEndLst.FirstOrDefault().wFxRateHKD == null ? 1 : (decimal)_monthEndLst.FirstOrDefault().wFxRateHKD;
                    //        decimal _fxRateExpense = _monthEndLst.FirstOrDefault().wCurTotExpFxRate == null ? 1 : (decimal)_monthEndLst.FirstOrDefault().wCurTotExpFxRate;
                    //        pCommissionRemark = Lang..txtCommCalc + pCurrCodeName + " X " + pCurrCodeHKDName + " ( 1 X " + _fxRateHKD.ToString(ConstantString.STR_AMT_FORMAT) + ")";
                    //        pExpenseFxRateRemark = Lang..txtFxRateIs + pCurrCodeName + " X " + pCurrCodeSettleName + " ( 1 X " + _fxRateExpense.ToString(ConstantString.STR_AMT_FORMAT) + ")";
                    //        pCommissionCutoff = pCurrCodeHKDName + "$" + _monthEndLst.Sum(p => (decimal)p.wCommissionCutoffHKD).ToString("#,###.0;-#,###.0") + "(" + pCurrCodeName + "$" + _monthEndLst.Sum(p => (decimal)p.wCommissionCutoff).ToString("#,###.0;-#,###.0") + ")";
                    //    }
                    //    else {
                    //        pCommissionCutoff = pCurrCodeName + "$" + _monthEndLst.Sum(p => (decimal)p.wCommissionCutoff).ToString("#,###.0;-#,###.0");
                    //    }
                    //}
                    //else {
                    //    pCommissionCutoff = pCurrCodeName + "$" + _monthEndLst.Sum(p => (decimal)p.wCommissionCutoff).ToString("#,###.0;-#,###.0");
                }

                List<GetSettleTranDtlSumResult> _commissionPaid = _commissionAll.Where(q => q.wTranType == "H_Paid").ToList();
                if (_commissionPaid.Any()) {
                    //_commissionCurrCode = Lang.txtCommission_Curr + Environment.NewLine;
                    foreach (var item in _commissionPaid.OrderBy(q => q.wCurrCode).GroupBy(x => x.wCurrCode).Select(x => new { group = x.Key }).ToList()) {
                        pCommissionCutoffPaid = pCommissionCutoffPaid + _info.GetCurrencyCName(item.group) + ": $" + (_commissionPaid.Where(q => q.wCurrCode == item.group).Sum(q => q.wComm)).ToString("#,###.0;-#,###.0") + Environment.NewLine;
                    }
                }
                //pCommissionCutoff = pCurrCodeName + "$" + _monthEndLst.Sum(p => (decimal)p.wCommissionCutoff).ToString("#,###.0;-#,###.0");

                //Set Not Display 消費Remark
                pExpenseRemark = "";
                pOrgExpenseRemark = "";
                pExpenseFxRateRemark = "";
                //
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = pYearMth.Substring(0, 4), PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = pYearMth.Substring(4, 2), PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = _monthEndLst.FirstOrDefault().wAgentCode, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pShareGrp", Value = _monthEndLst.FirstOrDefault().wShareGrp, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = _monthEndLst.FirstOrDefault().wAgentCName, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompCName", Value = (_comp != null ? _comp.wCName : ""), PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pUpdByCName", Value = (_usr != null ? _usr.wCName : ""), PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurrCode", Value = pCurrCode, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurrCodeName", Value = pCurrCodeName, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCommissionCutoff", Value = pCommissionCutoffPaid, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCommissionRemark", Value = pCommissionRemark, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pExpenseRemark", Value = pExpenseRemark, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pOrgExpenseRemark", Value = pOrgExpenseRemark, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pExpenseFxRateRemark", Value = pExpenseFxRateRemark, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLocationName", Value = pLocationName, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pSettleFxRateRemark", Value = pSettleFxRateRemark, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurrC_Roll", Value = _currC_Roll, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurrS_Roll", Value = _currS_Roll, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurrI_Roll", Value = _currI_Roll, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurrDn_Roll", Value = _currDn_Roll, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCommissionCurrCode", Value = pCommissionCutoffOrg, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTryRun", Value = pTryRunMode == "Y" ? Lang.txtForPreview : "", PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCommLocation", Value = pCommissionCutoffOrg == "" ? "" : Lang.txtPaidByMacau, PromptUser = false });

                // **********************************************************************************************************************
                // First Page
                if (_monthEndLst.Count() > 0) {
                    foreach (var item in _monthEndLst) {
                        item.wC_Roll = item.wC_Roll == 0 ? null : item.wC_Roll / 10000;
                        item.wS_Roll = item.wS_Roll == 0 ? null : item.wS_Roll / 10000;
                        item.wI_Roll = item.wI_Roll == 0 ? null : item.wI_Roll / 10000;
                        item.wCI_Roll = item.wCI_Roll == 0 ? null : item.wCI_Roll / 10000;
                        item.wTOTIOU_Roll = item.wTOTIOU_Roll == 0 ? null : item.wTOTIOU_Roll / 10000;
                        item.wDOWN_Roll = item.wDOWN_Roll == 0 ? null : item.wDOWN_Roll / 10000;
                        item.wCurTotExp = item.wCurTotExp == 0 ? null : -1 * item.wCurTotExp;
                        item.wCurTotExp_Card = item.wCurTotExp_Card == 0 ? null : -1 * item.wCurTotExp_Card;
                        item.wExpRemain = item.wExpRemain == 0 ? null : -1 * item.wExpRemain;
                        item.wPenaltyDeduct = item.wPenaltyDeduct == 0 ? null : -1 * item.wPenaltyDeduct;
                        item.wBFExpDeduct = item.wBFExpDeduct == 0 ? null : -1 * item.wBFExpDeduct;
                    }
                }

                if (_monthEndDtlLst.Count() > 0) {
                    foreach (var item in _monthEndDtlLst) {
                        item.wC_Roll = item.wC_Roll == 0 ? null : item.wC_Roll / 10000;
                        item.wS_Roll = item.wS_Roll == 0 ? null : item.wS_Roll / 10000;
                        item.wI_Roll = item.wI_Roll == 0 ? null : item.wI_Roll / 10000;
                        item.wCI_Roll = item.wCI_Roll == 0 ? null : item.wCI_Roll / 10000;
                        item.wTOTIOU_Roll = item.wTOTIOU_Roll == 0 ? null : item.wTOTIOU_Roll / 10000;
                        item.wDOWN_Roll = item.wDOWN_Roll == 0 ? null : item.wDOWN_Roll / 10000;
                        item.wCI_CommToComp = item.wCI_CommToComp == 0 ? null : -1 * item.wCI_CommToComp;
                    }
                }

                //rptSalarySummary.SetParam(_monthEndLst);
                rptSalarySummary.SetParam(_monthEndLst, pYearMth, pLangCode, __langList);
                rptSalarySummary.DataSource = _monthEndLst;

                //rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = "AA1", PromptUser = false });
                //rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = "周生", PromptUser = false });
                Bitmap _watermark = new Bitmap(1000, 800);
                Graphics _g = Graphics.FromImage(_watermark);
                StringFormat _strFormat = new StringFormat();
                _strFormat.Alignment = StringAlignment.Center;
                _strFormat.LineAlignment = StringAlignment.Center;
                _g.DrawString(pWatermark, new Font("Tahoma", 120), Brushes.LightGray, new RectangleF(0, 0, 1000, 800), _strFormat);
                rotateImage(_watermark, 45);

                if (!string.IsNullOrEmpty(pWatermark)) rptSalarySummary.Watermark = _watermark;
                rptSalarySummary.Run(false);

                // **********************************************************************************************************************
                // Include Summary Downline Detail
                AtRptSalarySummaryDownDtl_V2 rptSalarySummaryDownDtl = new AtRptSalarySummaryDownDtl_V2();
                if (pIsIncludeSummaryDownDtl == "Y") {
                    //List<spqGetCounterRollInfoResult> _RollDataLst = _info.GetCounterRollInfo(pCompNo, bCageCodeIn, pDate, pShift, pLineGrp).Distinct(new RollInfoComparer()).OrderBy(x => x.rAgentCode).ToList();
                    var _downDtlList = (from record in _monthEndDtlLst
                                        group record by new { record.wLocationGrp, record.wCurrCode, record.wSettleLevel, record.wDnAgentCode_Display } into temp
                                        select new GetRptMthEnd_V2Result() {
                                            wLocationGrp = temp.FirstOrDefault().wLocationGrp,
                                            wCurrCode = temp.FirstOrDefault().wCurrCode,
                                            wDnAgentCName = temp.FirstOrDefault().wDnAgentCName,
                                            wDnAgentCodeIn = temp.FirstOrDefault().wDnAgentCodeIn,
                                            wDnAgentCode = temp.FirstOrDefault().wDnAgentCode,
                                            wSettleLevel = temp.FirstOrDefault().wSettleLevel,
                                            wC_Roll = temp.Sum(s => s.wC_Roll),
                                            wS_Roll = temp.Sum(s => s.wS_Roll),
                                            wI_Roll = temp.Sum(s => s.wI_Roll),
                                            wCI_Roll = temp.Sum(s => s.wCI_Roll),
                                            //wAllRoll = temp.Sum(s => s.wAllRoll),
                                            wC_Comm = temp.Sum(s => s.wC_Comm),
                                            wS_Comm = temp.Sum(s => s.wS_Comm),
                                            wI_Comm = temp.Sum(s => s.wI_Comm),
                                            wCI_Comm = temp.Sum(s => s.wCI_Comm),
                                            wAllComm = temp.Sum(s => s.wC_Comm + s.wS_Comm + s.wI_Comm + s.wCI_Comm), //wC_Comm+wS_Comm+wI_Comm+wCI_Comm
                                            wC_Drink = temp.Sum(s => s.wC_Drink),
                                            wS_Drink = temp.Sum(s => s.wS_Drink),
                                            wI_Drink = temp.Sum(s => s.wI_Drink),
                                            wCI_Drink = temp.Sum(s => s.wCI_Drink),
                                            wTOTIOU_Roll = temp.Sum(s => s.wTOTIOU_Roll),
                                            wTOTIOU_Comm = temp.Sum(s => s.wTOTIOU_Comm),
                                            wTOTIOU_Drink = temp.Sum(s => s.wTOTIOU_Drink),
                                            wCI_CommToComp = temp.Sum(s => s.wCI_CommToComp),
                                            //wAllDrink = temp.Sum(s => s.wAllDrink),
                                            //wSettleLevel = temp.Sum(s => s.wSettleLevel)
                                        }).OrderBy(o => o.wLocationGrp).ThenBy(o => o.wCurrCode).ThenBy(o => o.wSettleLevel).ToList();


                    //rptSalarySummaryDownDtl.SetParam(_monthEndDtlLst);
                    //__langList = _info.GetRptLang(pLangCode, "rSalarySummaryDnDtl").ToList();

                    // MultiLang                   
                    //__langList = _info.GetRptLang(pLangCode, "rSalarySummaryDnDtl");
                    List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, "rSalarySummaryDnDtl");
                    langDict = new Dictionary<string, string>();
                    AddLangDict("txtAgent", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgent", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtFullName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtFullName", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtRollC", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRollC", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtRollS", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRollS", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtRollI", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRollI", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtAccRolling", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccRolling", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtC_Comm", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtC_Comm", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtS_Comm", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtS_Comm", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtI_Comm", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtI_Comm", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtCI_Comm", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCI_Comm", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtTotalComm", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotalComm", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtC_Drink", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtC_Drink", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtS_Drink", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtS_Drink", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtI_Drink", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtI_Drink", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtTotalDrink", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotalDrink", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtPage", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPage", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtTotal", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotal", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtGrandTotal", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtGrandTotal", "", "rSalarySummaryDnDtl"));
                    AddLangDict("txtTitleName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitleName", "", "rSalarySummaryDnDtl"));

                    rptSalarySummaryDownDtl.SetLang(pYearMth, pLangCode, langDict);
                    rptSalarySummaryDownDtl.SetRegion(_locGrpAllLst.ToList());
                    rptSalarySummaryDownDtl.DataSource = _downDtlList;
                    rptSalarySummaryDownDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = pYearMth.Substring(0, 4), PromptUser = false });
                    rptSalarySummaryDownDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = pYearMth.Substring(4, 2), PromptUser = false });
                    rptSalarySummaryDownDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });

                    if (!string.IsNullOrEmpty(pWatermark)) rptSalarySummaryDownDtl.Watermark = _watermark;
                    rptSalarySummaryDownDtl.Run(false);

                    rptSalarySummary.Document.Pages.AddRange(rptSalarySummaryDownDtl.Document.Pages);
                }

                // **********************************************************************************************************************
                //** FoodDrink start
                if (pIsIncludeFoodDrinkBF == "Y") {
                    List<GetRptFoodDrinkBFResult> _lst = new List<GetRptFoodDrinkBFResult>();
                    string pShowReturn = "N";
                    if (pYearMth != "" && pYearMth.Length == 6 && _monthEndLst.Count > 0) {
                        string _year = pYearMth.Substring(0, 4);
                        string _month = pYearMth.Substring(4, 2);
                        DateTime _yearMonthDt = new DateTime(Convert.ToInt32(_year), Convert.ToInt32(_month), 1);
                        _yearMonthDt = _yearMonthDt.AddMonths(1);
                        _year = _yearMonthDt.Year.ToString();
                        _month = _yearMonthDt.Month.ToString("00");

                        _lst = _info.GetFoodDrinkBF(0, "", (_monthEndLst.Where(q => q.wAgentCode != null && q.wAgentCode != "").FirstOrDefault().wAgentCodeIn) ?? "", _year, _month, "",
                                                    pShowReturn, "N", pLineGrp, pLocationGrp, "N").ToList<GetRptFoodDrinkBFResult>();
                    }

                    if (_lst.Count > 0) {
                        if (pCompNo == 0)
                            pCompaniesStr = Lang.typeCompAll;
                        //else if (_info.GetMCompany().Where(q => q.wCompNo == pCompNo).Any())
                        //    pCompaniesStr = string.Join(",", _info.GetMCompany().Where(q => q.wCompNo == pCompNo).Select(q => q.wCName).ToArray<string>());
                        else {
                            var comStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                            if (!string.IsNullOrEmpty(comStr)) pCompaniesStr = comStr;
                        }
                        char[] _ALChars = "DEFGHI".ToCharArray();
                        string _remark = (pLineGrp.ToUpper() != "Q" && pLocationGrp != "mac01") ? Lang.txtExpStatement : "";

                        AtRptSalarySummaryFoodDrinkBF_V2 rptSalarySummaryFoodDrinkBF = new AtRptSalarySummaryFoodDrinkBF_V2();

                        // MultiLang                   
                        __langList = _info.GetRptLang(pLangCode, "rFoodDrinkBF").ToList();
                        rptSalarySummaryFoodDrinkBF.SetLang(pYearMth, pLangCode, __langList);
                        rptSalarySummaryFoodDrinkBF.SetRegion(_locGrpAllLst.ToList());
                        rptSalarySummaryFoodDrinkBF.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = pYearMth.Substring(0, 4), PromptUser = false });
                        rptSalarySummaryFoodDrinkBF.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = pYearMth.Substring(4, 2), PromptUser = false });
                        rptSalarySummaryFoodDrinkBF.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pdesc", Value = _remark, PromptUser = false });
                        if (!string.IsNullOrEmpty(pWatermark)) rptSalarySummaryFoodDrinkBF.Watermark = _watermark;
                        rptSalarySummaryFoodDrinkBF.DataSource = _lst;

                        rptSalarySummaryFoodDrinkBF.Run(false);
                        rptSalarySummary.Document.Pages.AddRange(rptSalarySummaryFoodDrinkBF.Document.Pages);
                    }
                    //** FoodDrank End
                }

                // **********************************************************************************************************************
                //** Marker Report
                if (pIsIncludeMarkerRpt == "Y") {
                    NameValueCollection _queryString = new NameValueCollection();
                    _queryString.Add("pAgentCodeIn", pAgentCodeIns);
                    _queryString.Add("pCompanies", string.Join(",", _info.GetRptCompanyList(0, pLocationGrp, "A").Select(q => q.wCompNo).ToArray<int>()));
                    _queryString.Add("pShowAll", "");
                    _queryString.Add("pShowReturn", "N");
                    _queryString.Add("pRefNo", "");
                    _queryString.Add("pSettleDate", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATE));
                    _queryString.Add("pLineGrp", pLineGrp);
                    _queryString.Add("pIOUType", "N");
                    _queryString.Add("pSearchType", "O");
                    _queryString.Add("pShowSubLevel", "Y");
                    _queryString.Add("pShift", "3");
                    _queryString.Add("pShowOverDueOnly", "N");
                    _queryString.Add("pShowLevel", "0");
                    _queryString.Add("pLangCode", pLangCode);
                    var rpt = new AtRptMarkerReport(_queryString);
                    Document _doc = rpt.ExportDoc();
                    if (!_doc.Equals(new Document())) {
                        rptSalarySummary.Document.Pages.AddRange(_doc.Pages);
                    }
                    //** Marker End
                }

                // **********************************************************************************************************************
                //** ExpenseBF_Sum start
                List<GetRptExpenseBF_SumResult> _ExpenseBF_SumLst = new List<GetRptExpenseBF_SumResult>();
                if (pIsIncludeExpenseBF == "Y") {
                    if (pYearMth != "" && pYearMth.Length == 6) {
                        string _year = pYearMth.Substring(0, 4);
                        string _month = pYearMth.Substring(4, 2);
                        DateTime _yearMonthDt = new DateTime(Convert.ToInt32(_year), Convert.ToInt32(_month), 1);
                        //_yearMonthDt = _yearMonthDt.AddMonths(1);
                        _year = _yearMonthDt.Year.ToString();
                        _month = _yearMonthDt.Month.ToString("00");

                        _ExpenseBF_SumLst = _info.GetExpenseBF_Sum(pAgentCodeIns, _year, _month, pLineGrp, pLocationGrp).ToList<GetRptExpenseBF_SumResult>();
                    }

                    if (_ExpenseBF_SumLst.Count > 0) {
                        var _mAgent = _info.GetAgentByCodeIn(pAgentCodeIns).FirstOrDefault();
                        string _AgentCode_Display;
                        string _wCName;

                        _AgentCode_Display = _mAgent.wAgentCode_Display;
                        _wCName = _mAgent.wCName;

                        AtRptExpenseBF_Sum rptExpenseBF_Sum = new AtRptExpenseBF_Sum();
                        //MultiLang
                        //__langList = _info.GetRptLang(pLangCode, "rMthEndExpenseTran").ToList();

                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCodeIn", Value = pAgentCodeIns, PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = pYearMth.Substring(0, 4), PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = pYearMth.Substring(4, 2), PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLineGrp", Value = pLineGrp, PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pUpAgentCode_Display", Value = _AgentCode_Display, PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pUpCName", Value = _wCName, PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });

                        List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, "rExpenseBFDownLineSum");
                        langDict = new Dictionary<string, string>();
                        AddLangDict("txtTitle", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitle", Lang.typeREXPENSEBFSUMRPT_Report, "rExpenseBFDownLineSum"));    //下線欠前消費報表
                        AddLangDict("txtWarning", Lang.txtWarningExpense);                                                                                             // **下線消費欠款必需由上線承擔
                        AddLangDict("txtYearMth", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtYearMth", Lang.wMontly, "rExpenseBFDownLineSum"));                    //月份:
                        AddLangDict("txtPrtDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrtDate", Lang.txtPrintDate, "rExpenseBFDownLineSum"));                 // 列印日期:
                        AddLangDict("txtPrintedSite", _info.GetRptTranslatedCode(_langLst, pLangCode, "txlblPrintedSite", Lang.txtPrintLocation, "rExpenseBFDownLineSum"));         // 列印地點
                        AddLangDict("txtPage", _info.GetRptTranslatedCode(_langLst, pLangCode, "lblPage", Lang.wPrtPage, "rExpenseBFDownLineSum"));                         //頁數:
                        AddLangDict("txtAgentCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "lblAgentCode", Lang.txtAgentCode, "rExpenseBFDownLineSum"));           // 戶口
                        AddLangDict("txtAgentName", _info.GetRptTranslatedCode(_langLst, pLangCode, "lblAgentName", Lang.txtAgentName, "rExpenseBFDownLineSum"));           //名稱
                        AddLangDict("txtCurrCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "lblCurrCode", Lang.wCurrCode, "rExpenseBFDownLineSum"));                // 貨幣
                        AddLangDict("txtInAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "lblInAmt", Lang.txtBFExpenseWithDnAgent, "rExpenseBFDownLineSum"));        // 欠前消費(包下線)
                        AddLangDict("txtTotSetAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "lblTotSetAmt", Lang.txtShowSettle, "rExpenseBFDownLineSum"));              //已歸還
                        AddLangDict("txtCurBalAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "lblCurBalAmt", Lang.wCurExpRemain, "rExpenseBFDownLineSum"));          // 當月新增欠費
                        AddLangDict("txtBalAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "lblBalAmt", Lang.wTotExpRemain, "rExpenseBFDownLineSum"));                // 欠費總數
                        AddLangDict("txtExpYearMth", _info.GetRptTranslatedCode(_langLst, pLangCode, "lblExpYearMth", Lang.wBFExpByMth, "rExpenseBFDownLineSum"));          // 欠費月份
                        AddLangDict("txtTotBalAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotBalAmt", Lang.txtSum, "rExpenseBFDownLineSum"));                  //總和

                        //rptExpenseBF_Sum.SetParam(__langList, pLangCode);
                        rptExpenseBF_Sum.SetParam(langDict, pLangCode);
                        rptExpenseBF_Sum.DataSource = _ExpenseBF_SumLst;

                        rptExpenseBF_Sum.Run(false);
                        rptSalarySummary.Document.Pages.AddRange(rptExpenseBF_Sum.Document.Pages);
                    }
                    //** ExpenseBF_Sum End
                }

                //** Mth End Expense **********************************************************
                List<GetRptMthEndExpenseDtlResult> _rptMthEndExpenseDtlLocGrpLst = new List<GetRptMthEndExpenseDtlResult>();

                List<GetRptMthEndExpenseDtlResult> _rptMthEndExpenseDtlLst = new List<GetRptMthEndExpenseDtlResult>();
                List<GetRptMthEndExpenseResult> _rptMthEndExpenseLst = new List<GetRptMthEndExpenseResult>();
                List<GetRptMthEndExpense2Result> _rptMthEndExpenseLst2 = new List<GetRptMthEndExpense2Result>();
                string _newMthEndFormat = "N";
                if (_info.GetSysValueByItemCode("IS_ENABLE_NEW_MTHEXPENSE_REPORT") == "Y") {
                    _newMthEndFormat = "Y";
                }

                List<string> _LocationGrpLst = new List<string>();
                string _pLocGrp = string.Empty;

                if (pLocationGrpDtl == string.Empty) {
                    //for Loop location
                    _LocationGrpLst = _locGrpLst.Select(q => q.wLocationGrp).ToList();
                    _pLocGrp = string.Empty;
                } else {
                    _LocationGrpLst.Add(pLocationGrp);
                    _pLocGrp = pLocationGrp;
                }

                if (pIsIncludeMthEndExpense == "Y") {
                    string _year = string.Empty;
                    string _month = string.Empty;

                    if (pYearMth != "" && pYearMth.Length == 6) {
                        _year = pYearMth.Substring(0, 4);
                        _month = pYearMth.Substring(4, 2);
                        DateTime _yearMonthDt = new DateTime(Convert.ToInt32(_year), Convert.ToInt32(_month), 1);
                        //_yearMonthDt = _yearMonthDt.AddMonths(1);
                        _year = _yearMonthDt.Year.ToString();
                        _month = _yearMonthDt.Month.ToString("00");
                        _rptMthEndExpenseDtlLocGrpLst = _info.GetRptMthEndExpenseDtl(_pLocGrp, pAgentCodeIns, _year, _month).ToList<GetRptMthEndExpenseDtlResult>();
                        // 月結綜合版 : looping call
                        //if (_newMthEndFormat != "Y") {
                        //    _rptMthEndExpenseLst = _info.GetRptMthEndExpense(pLocationGrp, pAgentCodeIns, _year, _month, pTryRunMode).ToList<GetRptMthEndExpenseResult>();
                        //}
                        //else {
                        //    _rptMthEndExpenseLst2 = _info.GetRptMthEndExpense2(pLocationGrp, pAgentCodeIns, _year, _month, pTryRunMode).ToList<GetRptMthEndExpense2Result>();
                        //}
                    }

                    if (_rptMthEndExpenseDtlLocGrpLst.Count > 0) {
                        var _mAgent = _info.GetAgentByCodeIn(pAgentCodeIns).FirstOrDefault();
                        string _AgentCode_Display;
                        string _wCName;

                        _AgentCode_Display = _mAgent.wAgentCode_Display;
                        _wCName = _mAgent.wCName;

                        // Start 月結綜合版 looping
                        foreach (string _tmpLocGrp in _LocationGrpLst) {
                            _rptMthEndExpenseDtlLst = _rptMthEndExpenseDtlLocGrpLst.Where(q => q.wLocationGrp == _tmpLocGrp).ToList();

                            if (_rptMthEndExpenseDtlLst.Count == 0)
                                continue;

                            if (_newMthEndFormat != "Y") {
                                _rptMthEndExpenseLst = _info.GetRptMthEndExpense(_tmpLocGrp, pAgentCodeIns, _year, _month, pTryRunMode).ToList<GetRptMthEndExpenseResult>();
                            } else {
                                _rptMthEndExpenseLst2 = _info.GetRptMthEndExpense2(_tmpLocGrp, pAgentCodeIns, _year, _month, pTryRunMode).ToList<GetRptMthEndExpense2Result>();
                            }

                            if (_newMthEndFormat != "Y") {
                                AtRptMthEndExpenseTran _rptMthEndExpenseTran = new AtRptMthEndExpenseTran();
                                //MultiLang
                                //__langList = _info.GetRptLang(pLangCode, "rMthEndExpenseTran").ToList();

                                List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, "rMthEndExpenseTran");
                                langDict = new Dictionary<string, string>();
                                AddLangDict("txtTitle", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitle", "", "rMthEndExpenseTran"));
                                AddLangDict("txtDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDate", "", "rMthEndExpenseTran"));                //列印日期: 
                                AddLangDict("txtLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLocation", "", "rMthEndExpenseTran"));        //地區:
                                AddLangDict("txtCurrCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCurrCode", "", "rMthEndExpenseTran"));       //貨幣:
                                AddLangDict("txtDateFrom", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDateFrom", "", "rMthEndExpenseTran"));       //日期 由:
                                AddLangDict("txtDateTo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDateTo", "", "rMthEndExpenseTran"));           //到:
                                AddLangDict("txtAgentCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentCode", "", "rMthEndExpenseTran"));     //戶主:
                                AddLangDict("txtAgentCName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentCName", "", "rMthEndExpenseTran"));   //戶名:

                                AddLangDict("txtDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDate", "", "rMthEndExpenseTran"));           //日期
                                AddLangDict("txtExpGroup", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtExpGroup", "", "rMthEndExpenseTran"));   //類別
                                AddLangDict("txtCageName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCageName", "", "rMthEndExpenseTran"));   //場館
                                AddLangDict("txtExpType", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtExpType", "", "rMthEndExpenseTran"));     //類型
                                AddLangDict("txtRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRemark", "", "rMthEndExpenseTran"));       //備註
                                AddLangDict("txtQty", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtQty", "", "rMthEndExpenseTran"));             //數量
                                AddLangDict("txtPrice", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrice", "", "rMthEndExpenseTran"));         //單價
                                AddLangDict("txtTotAmount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotAmount", "", "rMthEndExpenseTran")); //總額

                                AddLangDict("txtTotAmount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotAmount", "", "rMthEndExpenseTran"));               // "總消費:"
                                AddLangDict("txtOverSpentRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtOverSpentRemark", "", "rMthEndExpenseTran"));   // "* 超額消費會在月息扣除"

                                AddLangDict("txtPage", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPage", "", "rMthEndExpenseTran"));           //"頁數: ";
                                AddLangDict("txtUpdBy", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUpdBy", "", "rMthEndExpenseTran"));           //"經手人:";

                                AddLangDict("txtOverSpentExp", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtOverSpentExp", "", "rMthEndExpenseTran"));
                                AddLangDict("txtExpiredExp", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtExpiredExp", "", "rMthEndExpenseTran"));
                                AddLangDict("txtAmtShouldPaid", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAmtShouldPaid", "", "rMthEndExpenseTran"));
                                AddLangDict("txtBonusPoint", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBonusPoint", "", "rMthEndExpenseTran"));
                                AddLangDict("txtBFBonusPoint", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBFBonusPoint", "", "rMthEndExpenseTran"));
                                AddLangDict("txtBonusPointThisMth", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBonusPointThisMth", "", "rMthEndExpenseTran"));
                                AddLangDict("txtTotBonusPoint", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotBonusPoint", "", "rMthEndExpenseTran"));
                                AddLangDict("txtSumExpense", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSumExpense", "", "rMthEndExpenseTran"));
                                AddLangDict("txtCardExpense", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCardExpense", "", "rMthEndExpenseTran"));
                                AddLangDict("txtTotExpense", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotExpense", "", "rMthEndExpenseTran"));
                                AddLangDict("txtExpBal", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtExpBal", "", "rMthEndExpenseTran"));
                                AddLangDict("txtExpDueDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtExpDueDate", "", "rMthEndExpenseTran"));
                                AddLangDict("txtWynnGrp", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtWynnGrp", "", "rMthEndExpenseTran"));
                                AddLangDict("txtCommonGrp", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCommonGrp", "", "rMthEndExpenseTran"));


                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCodeIn", Value = pAgentCodeIns, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pFrmDate", Value = _rptMthEndExpenseDtlLst.FirstOrDefault().wFrmDate.Value.ToString(ConstantString.STR_DATE), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pToDate", Value = _rptMthEndExpenseDtlLst.FirstOrDefault().wToDate.Value.ToString(ConstantString.STR_DATE), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLineGrp", Value = pLineGrp, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = _AgentCode_Display, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = _wCName, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() {
                                    Key = "pPrtDateTime",
                                    Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE),
                                    PromptUser = false
                                });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLocationName", Value = _info.GetMCompanyLocationCNameByLocationGrp(_tmpLocGrp), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurrCode", Value = _info.GetCurrCodeLocationGrp(_tmpLocGrp), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pUpdByCName", Value = _info.GetVwUsrCName(pUpdBy), PromptUser = false });
                                //_rptMthEndExpenseTran.SetParam(_rptMthEndExpenseLst, __langList, pLangCode);
                                _rptMthEndExpenseTran.SetParam(_rptMthEndExpenseLst, langDict, pLangCode);
                                _rptMthEndExpenseTran.DataSource = _rptMthEndExpenseDtlLst;
                                _rptMthEndExpenseTran.Run(false);
                                rptSalarySummary.Document.Pages.AddRange(_rptMthEndExpenseTran.Document.Pages);
                            } else {
                                string _payExpense = string.Empty;
                                string _sharePoint = string.Empty;
                                string _nonSharePoint = string.Empty;
                                if (_rptMthEndExpenseLst2.FirstOrDefault().wLocationGrp == "mac01") {
                                    _payExpense = Lang.txtMthEndExpense + _rptMthEndExpenseLst2.FirstOrDefault().wTtlPayExpense.ToString(ConstantString.STR_AMT_FORMAT);
                                    _sharePoint = Lang.txtMthEndShare + _rptMthEndExpenseLst2.FirstOrDefault().wBalPointShare.Value.ToString(ConstantString.STR_AMT_FORMAT);
                                    _nonSharePoint = Lang.txtMthEndNonShare + _rptMthEndExpenseLst2.FirstOrDefault().wBalPointNonShare.Value.ToString(ConstantString.STR_AMT_FORMAT);
                                } else {
                                    _payExpense = Lang.txtMthEndExpense + _rptMthEndExpenseLst2.FirstOrDefault().wTtlPayExpense.ToString(ConstantString.STR_AMT_FORMAT);
                                    _sharePoint = Lang.txtMthEndForeignShare + _rptMthEndExpenseLst2.FirstOrDefault().wBalPointShare.Value.ToString(ConstantString.STR_AMT_FORMAT);
                                }
                                AtRptMthEndExpenseTran2 _rptMthEndExpenseTran = new AtRptMthEndExpenseTran2();

                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCodeIn", Value = pAgentCodeIns, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pFrmDate", Value = _rptMthEndExpenseDtlLst.FirstOrDefault().wFrmDate.Value.ToString(ConstantString.STR_DATE), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pToDate", Value = _rptMthEndExpenseDtlLst.FirstOrDefault().wToDate.Value.ToString(ConstantString.STR_DATE), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLineGrp", Value = pLineGrp, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = _AgentCode_Display, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = _wCName, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() {
                                    Key = "pPrtDateTime",
                                    Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE),
                                    PromptUser = false
                                });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLocationName", Value = _info.GetMCompanyLocationCNameByLocationGrp(_tmpLocGrp), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurrCode", Value = _info.GetCurrCodeLocationGrp(_tmpLocGrp), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pUpdByCName", Value = _info.GetVwUsrCName(pUpdBy), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPayExpense", Value = _payExpense, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pBalShare", Value = _sharePoint, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pBalNonShare", Value = _nonSharePoint, PromptUser = false });
                                _rptMthEndExpenseTran.SetParam(_rptMthEndExpenseLst2);
                                _rptMthEndExpenseTran.DataSource = _rptMthEndExpenseDtlLst;
                                _rptMthEndExpenseTran.Run(false);
                                rptSalarySummary.Document.Pages.AddRange(_rptMthEndExpenseTran.Document.Pages);
                            }
                        }
                    }
                }
                //*****************************************************************************

                return ExportPDF(rptSalarySummary.Document);
            } else {
                if (pKioskType == "Y")
                    return PrintKioskNotRecord();
                else
                    return PrintNotRecord();
            }
        }

        private Bitmap rotateImage(Bitmap b, float angle) {
            //create a new empty bitmap to hold rotated image
            Bitmap returnBitmap = new Bitmap(b.Width, b.Height);
            //make a graphics object from the empty bitmap
            Graphics g = Graphics.FromImage(returnBitmap);
            //move rotation point to center of image
            g.TranslateTransform((float)b.Width / 2, (float)b.Height / 2);
            //rotate
            g.RotateTransform(angle);
            //move image back
            g.TranslateTransform(-(float)b.Width / 2, -(float)b.Height / 2);
            //draw passed in image onto graphics object
            g.DrawImage(b, new Point(0, 0));
            return returnBitmap;
        }
    }
}