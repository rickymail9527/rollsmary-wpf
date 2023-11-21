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
    /// 綜合碼佣糧單
    /// ExportAtRptSalaryComplex
    /// </summary>
    public class AtRptSalaryComplex_SelectReport2 : BaseActiveReport, IActiveReport {

        List<GetRptLangResult> __langList;
        public AtRptSalaryComplex_SelectReport2(NameValueCollection valCollect) {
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
            //if (_LocationGrp == "mac01") {
            //     return ExportAtRptSalarySummary_V2();
            // } 
            //else {
            // return ExportAtRptSalarySummary_V2_Foreign();
            return ExportAtRptSalaryComplex();
            // }         
            //return EmptyPDFDocument;
        }

        private byte[] ExportAtRptSalaryComplex() {
            string pLocationGrp = "";
            string pTryRunMode = "";
            string pIsIncludeSummaryDownDtl = "Y";
            string pIsIncludeFoodDrinkBF = "Y";
            string pIsIncludeMarkerRpt = "Y";
            string pIsIncludeExpenseBF = "Y";
            string pIsIncludeMthEndExpense = "Y";
            string pLocationGrpDtl = "";
            //  string _txtTitleName, _txtFullName, _txtC_Comm, _txtS_Comm, _txtI_Comm, _txtTotal;

            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pAgentCodeIns"] is string) pAgentCodeIns = __valCollect["pAgentCodeIns"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pUpdBy"] is string) pUpdBy = __valCollect["pUpdBy"].ToString();
            if (__valCollect["pWatermark"] is string) pWatermark = __valCollect["pWatermark"].ToString();
            if (__valCollect["pKioskType"] is string) pKioskType = __valCollect["pKioskType"].ToString();
            if (__valCollect["pTryRunMode"] is string) pTryRunMode = __valCollect["pTryRunMode"].ToString();
            if (__valCollect["pIsIncludeSummaryDownDtl"] is string) pIsIncludeSummaryDownDtl = __valCollect["pIsIncludeSummaryDownDtl"].ToString();
            if (__valCollect["pIsIncludeFoodDrinkBF"] is string) pIsIncludeFoodDrinkBF = __valCollect["pIsIncludeFoodDrinkBF"].ToString();
            if (__valCollect["pIsIncludeMarkerRpt"] is string) pIsIncludeMarkerRpt = __valCollect["pIsIncludeMarkerRpt"].ToString();
            if (__valCollect["pIsIncludeExpenseBF"] is string) pIsIncludeExpenseBF = __valCollect["pIsIncludeExpenseBF"].ToString();
            if (__valCollect["pIsIncludeMthEndExpense"] is string) pIsIncludeMthEndExpense = __valCollect["pIsIncludeMthEndExpense"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pLocationGrpDtl"] is string) pLocationGrpDtl = __valCollect["pLocationGrpDtl"].ToString();
            //string _langCode = _wcf.GetWrittenLangByAgentCodeIn(pAgentCodeIns);
            string _langCode = pLangCode;
            //pCompNo = 10;
            //pYearMth = "201206";
            //pAgentCodeIns = "1000000158";            
            //Data.DataContext.StaticSysContext.GetCompanyResult _comp = _info.GetCompany(pCompNo);
            //Data.DataContext.StaticSysContext.GetCompanyResult _comp = _info.GetCompany(pCompNo);
            var rpt = new ReportInfo();
            String CageStr = rpt.GetRptFnCagesStr(string.Empty, string.Empty, pCageCodeIn, StatusType.ALL);

            List<GetCountryListResult> _locGrpLst = _info.GetCountryList();

            Int64 _updBy = -1;
            if (!Int64.TryParse(pUpdBy, out _updBy))
                _updBy = -1;
            GetRptMUsrByIdResult _usr = (_updBy > 0) ? _info.GetMUsrById(_updBy) : null;

            AtRptSalary_Complex_V2 rptSalarySummary_V2 = new AtRptSalary_Complex_V2();
            AtRptSalary_ComplexLite_V2 rptSalarySummaryLite_V2 = new AtRptSalary_ComplexLite_V2();

            List<GetMthEndRpt_ComplexResult> _monthEndLst = _info.GetMthEndRptComplex(pYearMth, pAgentCodeIns, pLineGrp, pTryRunMode, "").ToList();
            List<GetMthEndRpt_V2Result> _monthEndDtlLst = _info.GetMthEndRptDetailComplex(0, string.Empty, pYearMth, pAgentCodeIns, pLineGrp, "N", pLocationGrpDtl, pTryRunMode).OrderBy(q => q.wSettleLevel).ThenBy(q => q.wDnAgentCode).ThenBy(q => q.wCompNo).ToList();
            List<GetMthEndRptComplexDtlSumResult> _monthEndDtlSumList = _info.GetMthEndRptComplexDtlSum(pYearMth, pAgentCodeIns, pLineGrp, pLocationGrpDtl, pTryRunMode).ToList();

            if (_monthEndLst.Count() > 0 || _monthEndDtlLst.Count() > 0) {
                __langList = _info.GetRptLang(_langCode, "rSalarySummary").ToList();



                // **********************************************************************************************************************
                // First Page
                rptSalarySummary_V2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = pYearMth.Substring(0, 4), PromptUser = false });
                rptSalarySummary_V2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = pYearMth.Substring(4, 2), PromptUser = false });
                rptSalarySummary_V2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = _monthEndLst.FirstOrDefault().wAgentCode, PromptUser = false });
                rptSalarySummary_V2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pShareGrp", Value = _monthEndLst.FirstOrDefault().wShareGrp, PromptUser = false });
                rptSalarySummary_V2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = _monthEndLst.FirstOrDefault().wAgentCName, PromptUser = false });
                //rptSalarySummary_V2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompCName", Value = (_comp != null ? _comp.wCName : ""), PromptUser = false });
                rptSalarySummary_V2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompCName", Value = (CageStr), PromptUser = false });
                rptSalarySummary_V2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pUpdByCName", Value = (_usr != null ? _usr.wCName : ""), PromptUser = false });
                rptSalarySummary_V2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });
                //rptSalarySummary_V2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = (_comp != null ? _comp.wCName : ""), PromptUser = false });
                rptSalarySummary_V2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = (CageStr), PromptUser = false });
                rptSalarySummary_V2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });
                //  rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCommissionCutoff", Value = pCommissionCutoff, PromptUser = false });
                rptSalarySummary_V2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTryRun", Value = pTryRunMode == "Y" ? Lang.txtForPreview : "", PromptUser = false });
                if (_monthEndLst.Count() > 0) {
                    foreach (var item in _monthEndLst) {
                        if (item.wType == "Roll" || item.wType == "RollTotal") {
                            item.wHKD = item.wHKD == 0 ? null : item.wHKD / 10000;
                            item.wCNY = item.wCNY == 0 ? null : item.wCNY / 10000;
                            item.wPHP = item.wPHP == 0 ? null : item.wPHP / 10000;
                            item.wAUD = item.wAUD == 0 ? null : item.wAUD / 10000;
                            item.wKRW = item.wKRW == 0 ? null : item.wKRW / 10000;
                            item.wUSD = item.wUSD == 0 ? null : item.wUSD / 10000;
                            item.wVND = item.wVND == 0 ? null : item.wVND / 10000;

                            // 下線
                            item.wDnHKD = item.wDnHKD == 0 ? null : item.wDnHKD / 10000;
                            item.wDnCNY = item.wDnCNY == 0 ? null : item.wDnCNY / 10000;
                            item.wDnPHP = item.wDnPHP == 0 ? null : item.wDnPHP / 10000;
                            item.wDnAUD = item.wDnAUD == 0 ? null : item.wDnAUD / 10000;
                            item.wDnKRW = item.wDnKRW == 0 ? null : item.wDnKRW / 10000;
                            item.wDnUSD = item.wDnUSD == 0 ? null : item.wDnUSD / 10000;
                            item.wDnVND = item.wDnVND == 0 ? null : item.wDnVND / 10000;

                        }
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

                List<GetMthEndRptComplexDtlSumResult> _DtlSumList = _monthEndDtlSumList.Where(q => q.wReportType == "D_PointExp" || q.wReportType == "D_CommExp" || q.wReportType == "D_CommPen").ToList();
                List<GetMthEndRptComplexDtlSumResult> _otherList = _monthEndDtlSumList.Where(q => q.wReportType != "D_PointExp" && q.wReportType != "D_CommExp" && q.wReportType != "D_CommPen").ToList();
                rptSalarySummary_V2.SetParam(_DtlSumList, _otherList);
                rptSalarySummary_V2.DataSource = _monthEndLst.Where(q => q.wType == "Roll" || q.wType == "RollTotal" || q.wType == "CommDtl" || q.wType == "CommTotal").ToList();

                //rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = "AA1", PromptUser = false });
                //rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = "周生", PromptUser = false });
                Bitmap _watermark = new Bitmap(1000, 800);
                Graphics _g = Graphics.FromImage(_watermark);
                StringFormat _strFormat = new StringFormat();
                _strFormat.Alignment = StringAlignment.Center;
                _strFormat.LineAlignment = StringAlignment.Center;
                _g.DrawString(pWatermark, new Font("Tahoma", 120), Brushes.LightGray, new RectangleF(0, 0, 1000, 800), _strFormat);
                rotateImage(_watermark, 45);

                if (!string.IsNullOrEmpty(pWatermark)) rptSalarySummary_V2.Watermark = _watermark;
                rptSalarySummary_V2.Run(false);

                //int? ErrCode = 0;
                //string pMsg = string.Empty;
                //List<GetFoodDrinkBalSummaryForReportResult> _foodDrinkBalLst = _info.GetFoodDrinkBalSummaryForReport(new GetFoodDrinkBalSummaryForReportRt() {
                //    pCompNo = pCompNo,
                //    pYearMth = pYearMth,
                //    pAgentCodeIn = pAgentCodeIn,
                //    pLineGrp = pLineGrp,
                //    pTranType = "H",
                //    pIsSummary = "Y",
                //    pCreateRec = "Y",
                //    pTryRunMode = (pTryRunMode == "Y") ? "1" : "0",
                //    pLocationGrp = pLocationGrp,
                //    pGlobalPointFxRate = 1,
                //    pFxRate_ForeignToHKD = 0,
                //    pCurrFxRateLst = null,
                //    pUpdBy = 0,
                //}, ref ErrCode, ref pMsg);

                List<GetFoodDrinkBalSummaryForReportResult> _foodDrinkBalLst = _info.GetFoodDrinkBalSummaryForReport(pYearMth, pAgentCodeIns, pTryRunMode);

                // *****************************************
                // Salary Lite version
                //*************************************
                rptSalarySummaryLite_V2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = pYearMth.Substring(0, 4), PromptUser = false });
                rptSalarySummaryLite_V2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = pYearMth.Substring(4, 2), PromptUser = false });
                rptSalarySummaryLite_V2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = _monthEndLst.FirstOrDefault().wAgentCode, PromptUser = false });
                rptSalarySummaryLite_V2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pShareGrp", Value = _monthEndLst.FirstOrDefault().wShareGrp, PromptUser = false });
                rptSalarySummaryLite_V2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = _monthEndLst.FirstOrDefault().wAgentCName, PromptUser = false });
                rptSalarySummaryLite_V2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompCName", Value = (CageStr), PromptUser = false });
                rptSalarySummaryLite_V2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pUpdByCName", Value = (_usr != null ? _usr.wCName : ""), PromptUser = false });
                rptSalarySummaryLite_V2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = pLangCode == "en-GB" ? __compGroupEName : __compGroupName, PromptUser = false });
                rptSalarySummaryLite_V2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = (CageStr), PromptUser = false });
                rptSalarySummaryLite_V2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });
                rptSalarySummaryLite_V2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTryRun", Value = pTryRunMode == "Y" ? Lang.txtForPreview : "", PromptUser = false });

                //rptSalarySummaryLite_V2.SetParam(_monthEndLst, pYearMth, _langCode);
                rptSalarySummaryLite_V2.SetParam(_foodDrinkBalLst, pYearMth, _langCode);
                if (!string.IsNullOrEmpty(pWatermark)) rptSalarySummaryLite_V2.Watermark = _watermark;
                rptSalarySummaryLite_V2.Run(false);
                rptSalarySummary_V2.Document.Pages.AddRange(rptSalarySummaryLite_V2.Document.Pages);




                // **********************************************************************************************************************
                // Add old version salary summary page (ALl Location)
                List<GetSettleTranLstByAgentAndYearMthResult> _settleTranNoLst = new List<GetSettleTranLstByAgentAndYearMthResult>();
                _settleTranNoLst = _info.GetSettleTranLstByAgentAndYearMth(pYearMth, pAgentCodeIns, pTryRunMode);

                List<GetRptLangResult> _langList = _info.GetRptLang(pLangCode, "rSalarySummary");
                langDict = new Dictionary<string, string>();
                AddLangDict("txtTitleName", _info.GetRptTranslatedCode(_langList, pLangCode, "txtTitleName", "", "rSalarySummary"));
                AddLangDict("txtNo", _info.GetRptTranslatedCode(_langList, pLangCode, "txtNo", "", "rSalarySummary"));
                AddLangDict("txtFullName", _info.GetRptTranslatedCode(_langList, pLangCode, "txtFullName", "", "rSalarySummary"));
                AddLangDict("txtPrintLocation", _info.GetRptTranslatedCode(_langList, pLangCode, "txtPrintLocation", "", "rSalarySummary"));
                AddLangDict("txtClubName", _info.GetRptTranslatedCode(_langList, pLangCode, "txtClubName", "", "rSalarySummary"));
                AddLangDict("txtUpdBy", _info.GetRptTranslatedCode(_langList, pLangCode, "txtUpdBy", "", "rSalarySummary"));
                AddLangDict("txtPrintDate", _info.GetRptTranslatedCode(_langList, pLangCode, "txtPrintDate", "", "rSalarySummary"));
                AddLangDict("txtRollC", _info.GetRptTranslatedCode(_langList, pLangCode, "txtRollC", "", "rSalarySummary"));
                AddLangDict("txtC_Comm", _info.GetRptTranslatedCode(_langList, pLangCode, "txtC_Comm", "", "rSalarySummary"));
                AddLangDict("txtRollS", _info.GetRptTranslatedCode(_langList, pLangCode, "txtRollS", "", "rSalarySummary"));
                AddLangDict("txtS_Comm", _info.GetRptTranslatedCode(_langList, pLangCode, "txtS_Comm", "", "rSalarySummary"));
                AddLangDict("txtRollI", _info.GetRptTranslatedCode(_langList, pLangCode, "txtRollI", "", "rSalarySummary"));
                AddLangDict("txtI_Comm", _info.GetRptTranslatedCode(_langList, pLangCode, "txtI_Comm", "", "rSalarySummary"));
                AddLangDict("txtRollDn", _info.GetRptTranslatedCode(_langList, pLangCode, "txtRollDn", "", "rSalarySummary"));
                AddLangDict("txtDiffIncome", _info.GetRptTranslatedCode(_langList, pLangCode, "txtDiffIncome", "", "rSalarySummary"));
                AddLangDict("txtAvailDrink", _info.GetRptTranslatedCode(_langList, pLangCode, "txtAvailDrink", "", "rSalarySummary"));
                AddLangDict("txtBFDrink", _info.GetRptTranslatedCode(_langList, pLangCode, "txtBFDrink", "", "rSalarySummary"));
                AddLangDict("txtExpense", _info.GetRptTranslatedCode(_langList, pLangCode, "txtExpense", "", "rSalarySummary"));
                AddLangDict("txtCardExpense", _info.GetRptTranslatedCode(_langList, pLangCode, "txtCardExpense", "", "rSalarySummary"));
                AddLangDict("txtDrinkBal", _info.GetRptTranslatedCode(_langList, pLangCode, "txtDrinkBal", "", "rSalarySummary"));
                AddLangDict("txtTotal", _info.GetRptTranslatedCode(_langList, pLangCode, "txtTotal", "", "rSalarySummary"));
                AddLangDict("txtAgentTotalRolling", _info.GetRptTranslatedCode(_langList, pLangCode, "txtAgentTotalRolling", "", "rSalarySummary"));
                AddLangDict("txtLineTotalRolling", _info.GetRptTranslatedCode(_langList, pLangCode, "txtLineTotalRolling", "", "rSalarySummary"));
                AddLangDict("txtAccExp", _info.GetRptTranslatedCode(_langList, pLangCode, "txtAccExp", "", "rSalarySummary"));
                AddLangDict("txtAccOverdueInterest", _info.GetRptTranslatedCode(_langList, pLangCode, "txtAccOverdueInterest", "", "rSalarySummary"));
                AddLangDict("txtCommDeductExp", _info.GetRptTranslatedCode(_langList, pLangCode, "txtCommDeductExp", "", "rSalarySummary"));
                AddLangDict("txtCommDeductExpireInt", _info.GetRptTranslatedCode(_langList, pLangCode, "txtCommDeductExpireInt", "", "rSalarySummary"));
                AddLangDict("txtAccDrinkOverUse", _info.GetRptTranslatedCode(_langList, pLangCode, "txtAccDrinkOverUse", "", "rSalarySummary"));
                AddLangDict("txtDrinkToCash", _info.GetRptTranslatedCode(_langList, pLangCode, "txtDrinkToCash", "", "rSalarySummary"));
                AddLangDict("txtBalance", _info.GetRptTranslatedCode(_langList, pLangCode, "txtBalance", "", "rSalarySummary"));
                AddLangDict("txtBalance", _info.GetRptTranslatedCode(_langList, pLangCode, "txtBalance", "", "rSalarySummary"));
                AddLangDict("txtCustomerSignature", _info.GetRptTranslatedCode(_langList, pLangCode, "txtCustomerSignature", "", "rSalarySummary"));
                AddLangDict("txtReceivable", _info.GetRptTranslatedCode(_langList, pLangCode, "txtReceivable", "", "rSalarySummary"));
                AddLangDict("txtPayable", _info.GetRptTranslatedCode(_langList, pLangCode, "txtPayable", "", "rSalarySummary"));

                AddLangDict("txtMacauDrinkTransfer", _info.GetRptTranslatedCode(_langList, pLangCode, "txtMacauDrinkTransfer", "", "rSalarySummary"));


                foreach (var settleTranNo in _settleTranNoLst) {
                    //List<spqGetMthEndRpt_V2Result> _mthEndLst = _wcf.GetMthEndRptHeader_V2(0, pYearMth, pAgentCodeIns, pLineGrp, "N", settleTranNo.wLocationGrp, pTryRunMode).ToList();
                    //List<spqGetMthEndRpt_V2Result> _mthEndDtlLst = _wcf.GetMthEndRptDetail_V2(0, pYearMth, pAgentCodeIns, pLineGrp, "N", settleTranNo.wLocationGrp, pTryRunMode).OrderBy(q => q.wSettleLevel).ThenBy(q => q.wDnAgentCode).ThenBy(q => q.wCompNo).ToList();
                    string _currShowType = "A";
                    // LoopHandle:
                    List<GetMthEndRpt_ComplexDtlResult> _mthEndLst = _info.GetMthEndRptHeader_ComplexDtl(0, string.Empty, pYearMth, pAgentCodeIns, pLineGrp, "N", settleTranNo.wLocationGrp, pTryRunMode, _currShowType).ToList();
                    List<GetMthEndRpt_ComplexDtlResult> _mthEndDtlLst = _info.GetMthEndRptDetail_ComplexDtl(0, string.Empty, pYearMth, pAgentCodeIns, pLineGrp, "N", settleTranNo.wLocationGrp, pTryRunMode, _currShowType).OrderBy(q => q.wSettleLevel).ThenBy(q => q.wDnAgentCode).ThenBy(q => q.wCompNo).ToList();

                    if (_mthEndLst.Count() > 0 || _mthEndDtlLst.Count() > 0) {
                        string pLocationName = _info.GetMCompanyLocationCNameByLocationGrp(settleTranNo.wLocationGrp, pLangCode);
                        string pCurrCode = _info.GetCurrCodeLocationGrp(settleTranNo.wLocationGrp);
                        string pCurrCodeName = _info.GetCurrencyCName(pCurrCode);
                        string pCurrCodeHKDName = _info.GetCurrencyCName("HKD");
                        string pCurrCodeRMBName = _info.GetCurrencyCName("CNY");
                        string pCurrCodeSettleName = pCurrCodeName;
                        string pExpenseRemark = Lang.txtOrgExpenseIs + pCurrCodeName + "$" + _mthEndLst.Sum(p => (decimal)p.wCurTotExp_Org).ToString("#,###.0;-#,###.0");
                        string pOrgExpenseRemark = Lang.txtExpenseIs + pCurrCodeName + "$" + _mthEndLst.Sum(p => (decimal)p.wCurTotExp).ToString("#,###.0;-#,###.0");
                        string pExpenseFxRateRemark = "";
                        string pCommissionCutoffPaid = "";
                        string pCommissionCutoffOrg = "";



                        if (settleTranNo.wLocationGrp == "mac01") {
                            List<GetSettleTranDtlSumResult> _commissionPaid = _info.GetSettleTranDtlSum(pYearMth, "", pAgentCodeIns, settleTranNo.wLocationGrp, pLineGrp, pTryRunMode, "H_Paid").ToList();
                            if (_commissionPaid.Any()) {
                                foreach (var item in _commissionPaid.OrderBy(q => q.wCurrCode).GroupBy(x => x.wCurrCode).Select(x => new { group = x.Key }).ToList()) {
                                    pCommissionCutoffPaid = pCommissionCutoffPaid + _info.GetCurrencyCName(item.group) + ": $" + (_commissionPaid.Where(q => q.wCurrCode == item.group).Sum(q => q.wComm)).ToString("#,###.0;-#,###.0") + Environment.NewLine;
                                }
                            }


                            AtRptSalarySummaryLocalComplex rptLocal_Old = new AtRptSalarySummaryLocalComplex();
                            rptLocal_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = pYearMth.Substring(0, 4), PromptUser = false });
                            rptLocal_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = pYearMth.Substring(4, 2), PromptUser = false });
                            rptLocal_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = _mthEndLst.FirstOrDefault().wAgentCode, PromptUser = false });
                            rptLocal_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pShareGrp", Value = _mthEndLst.FirstOrDefault().wShareGrp, PromptUser = false });
                            rptLocal_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = _mthEndLst.FirstOrDefault().wAgentCName, PromptUser = false });
                            rptLocal_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompCName", Value = (CageStr), PromptUser = false });
                            rptLocal_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pUpdByCName", Value = (_usr != null ? _usr.wCName : ""), PromptUser = false });
                            rptLocal_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = pLangCode == "en-GB" ? __compGroupEName : __compGroupName, PromptUser = false });
                            rptLocal_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = pLangCode == "en-GB" ? __compMainShortEName : __compMainShortName, PromptUser = false });
                            rptLocal_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });
                            rptLocal_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCommissionCutoff", Value = pCommissionCutoffPaid, PromptUser = false });
                            rptLocal_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTryRun", Value = pTryRunMode == "Y" ? Lang.txtForPreview : "", PromptUser = false });
                            rptLocal_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pShowTypeName", Value = _currShowType == "A" ? Lang.txtChipTypeA : Lang.txtChipTypeB, PromptUser = false });
                            if (_mthEndLst.Count() > 0) {
                                foreach (var item in _mthEndLst) {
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

                            if (_mthEndDtlLst.Count() > 0) {
                                foreach (var item in _mthEndDtlLst) {
                                    item.wC_Roll = item.wC_Roll == 0 ? null : item.wC_Roll / 10000;
                                    item.wS_Roll = item.wS_Roll == 0 ? null : item.wS_Roll / 10000;
                                    item.wI_Roll = item.wI_Roll == 0 ? null : item.wI_Roll / 10000;
                                    item.wCI_Roll = item.wCI_Roll == 0 ? null : item.wCI_Roll / 10000;
                                    item.wTOTIOU_Roll = item.wTOTIOU_Roll == 0 ? null : item.wTOTIOU_Roll / 10000;
                                    item.wDOWN_Roll = item.wDOWN_Roll == 0 ? null : item.wDOWN_Roll / 10000;
                                    item.wCI_CommToComp = item.wCI_CommToComp == 0 ? null : -1 * item.wCI_CommToComp;
                                }
                            }

                            rptLocal_Old.SetParam(_mthEndLst, pYearMth, _langCode, langDict);
                            rptLocal_Old.DataSource = _mthEndLst;

                            Bitmap _watermark_old = new Bitmap(1000, 800);
                            Graphics _gh = Graphics.FromImage(_watermark_old);
                            StringFormat _strFormat_old = new StringFormat();
                            _strFormat_old.Alignment = StringAlignment.Center;
                            _strFormat_old.LineAlignment = StringAlignment.Center;
                            _g.DrawString(pWatermark, new Font("Tahoma", 120), Brushes.LightGray, new RectangleF(0, 0, 1000, 800), _strFormat_old);
                            rotateImage(_watermark, 45);

                            if (!string.IsNullOrEmpty(pWatermark)) rptLocal_Old.Watermark = _watermark_old;
                            rptLocal_Old.Run(false);

                            rptSalarySummary_V2.Document.Pages.AddRange(rptLocal_Old.Document.Pages);
                        } else {
                            AtRptSalarySummaryForeignComplex rptForeign_Old = new AtRptSalarySummaryForeignComplex();
                            //
                            List<GetMthEndRpt_ComplexDtlResult> _monthEndLstLoc = _info.GetMthEndRptHeader_ComplexDtl(0, string.Empty, pYearMth, pAgentCodeIns, pLineGrp, "N", settleTranNo.wLocationGrp, pTryRunMode, _currShowType).ToList();
                            GetMthEndRpt_ComplexDtlResult _rec = _monthEndLstLoc.FirstOrDefault();
                            string pSettleFxRateRemark = "";
                            List<GetSettleTranDtlFxRateResult> _settleDtlFxRateLst = null;
                            if (_monthEndLstLoc.Count() > 0) {
                                _settleDtlFxRateLst = _info.GetSettleTranDtlFxRate(pAgentCodeIns, settleTranNo.wLocationGrp, _rec.wSettleTranNo, pTryRunMode)
                                                                .OrderBy(q => q.wToCurrCode).ThenBy(q => q.wFrCurrCode).ToList();
                                foreach (var item in _settleDtlFxRateLst) {
                                    pSettleFxRateRemark = pSettleFxRateRemark + item.wFrCurrCName + Lang.txtExchangeSimple + item.wToCurrCName + ": " +
                                                                Convert.ToDecimal(item.wFxRate).ToString("#,##0.####") + Environment.NewLine;
                                }
                                pSettleFxRateRemark = pSettleFxRateRemark + Lang.txtExpenseFxRate + ": " + Convert.ToDecimal(_rec.wGlobalPointFxRateToLocal).ToString("#,##0.####") + Environment.NewLine +
                                              ((_rec.wGlobalPointUse_InHKD_Real != 0) ? Lang.txtPointUse_InHKD_Real + ": " + Convert.ToDecimal(_rec.wGlobalPointUse_InHKD_Real).ToString("#,##0.####") : "");
                            }


                            //
                            decimal _sBase = 10000;
                            List<GetMthEndRptForeignRolling_V2Result> _monthEndRoll = _info.GetMthEndRptForeignRolling_V2(pYearMth, pAgentCodeIns, settleTranNo.wLocationGrp);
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

                            //__langList = _info.GetRptLang(_langCode, "rSalarySummary").ToList();
                            //
                            List<GetSettleTranDtlSumResult> _commissionAll = _info.GetSettleTranDtlSum(pYearMth, "", pAgentCodeIns, settleTranNo.wLocationGrp, pLineGrp, pTryRunMode, "").ToList();
                            if (_monthEndLstLoc.Count() > 0) {
                                if (_monthEndLstLoc.FirstOrDefault().wCommissionCutoffHKD != null) {
                                    //pCommissionRemark = pCurrCodeHKDName + "$" + _monthEndLst.Sum(p => (decimal)p.wCommissionCutoffHKD).ToString("#,###.0;-#,###.0");
                                    List<GetSettleTranDtlSumResult> _commission = _commissionAll.Where(q => q.wTranType == "H_Org").ToList();
                                    if (_commission.Any()) {
                                        //_commissionCurrCode = Lang.txtCommission_Curr + Environment.NewLine;
                                        foreach (var item in _commission.OrderBy(q => q.wCurrCode).GroupBy(x => x.wCurrCode).Select(x => new { group = x.Key }).ToList()) {
                                            pCommissionCutoffOrg = pCommissionCutoffOrg + _info.GetCurrencyCName(item.group) + ": $" + (_commission.Where(q => q.wCurrCode == item.group).Sum(q => q.wComm)).ToString("#,###.0;-#,###.0") + Environment.NewLine;
                                        }

                                    }
                                }
                            }
                            List<GetSettleTranDtlSumResult> _commissionPaid = _commissionAll.Where(q => q.wTranType == "H_Paid").ToList();
                            if (_commissionPaid.Any()) {
                                foreach (var item in _commissionPaid.OrderBy(q => q.wCurrCode).GroupBy(x => x.wCurrCode).Select(x => new { group = x.Key }).ToList()) {
                                    pCommissionCutoffPaid = pCommissionCutoffPaid + _info.GetCurrencyCName(item.group) + ": $" + (_commissionPaid.Where(q => q.wCurrCode == item.group).Sum(q => q.wComm)).ToString("#,###.0;-#,###.0") + Environment.NewLine;
                                }
                            }
                            //
                            rptForeign_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = pYearMth.Substring(0, 4), PromptUser = false });
                            rptForeign_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = pYearMth.Substring(4, 2), PromptUser = false });
                            rptForeign_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = _mthEndLst.FirstOrDefault().wAgentCode, PromptUser = false });
                            rptForeign_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pShareGrp", Value = _mthEndLst.FirstOrDefault().wShareGrp, PromptUser = false });
                            rptForeign_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = _mthEndLst.FirstOrDefault().wAgentCName, PromptUser = false });
                            rptForeign_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompCName", Value = (CageStr), PromptUser = false });
                            rptForeign_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pUpdByCName", Value = (_usr != null ? _usr.wCName : ""), PromptUser = false });
                            rptForeign_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = pLangCode == "en-GB" ? __compGroupEName : __compGroupName, PromptUser = false });
                            rptForeign_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurrCode", Value = pCurrCode, PromptUser = false });
                            rptForeign_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurrCodeName", Value = pCurrCodeName, PromptUser = false });
                            rptForeign_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCommissionCutoff", Value = pCommissionCutoffPaid, PromptUser = false });
                            rptForeign_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pExpenseRemark", Value = pExpenseRemark, PromptUser = false });
                            rptForeign_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pOrgExpenseRemark", Value = pOrgExpenseRemark, PromptUser = false });
                            rptForeign_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pExpenseFxRateRemark", Value = pExpenseFxRateRemark, PromptUser = false });
                            rptForeign_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLocationName", Value = settleTranNo.wLocationCName, PromptUser = false });
                            rptForeign_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = pLangCode == "en-GB" ? __compMainShortEName : __compMainShortName, PromptUser = false });

                            rptForeign_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });
                            rptForeign_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pSettleFxRateRemark", Value = pSettleFxRateRemark, PromptUser = false });
                            rptForeign_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurrC_Roll", Value = _currC_Roll, PromptUser = false });
                            rptForeign_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurrS_Roll", Value = _currS_Roll, PromptUser = false });
                            rptForeign_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurrI_Roll", Value = _currI_Roll, PromptUser = false });
                            rptForeign_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurrDn_Roll", Value = _currDn_Roll, PromptUser = false });
                            rptForeign_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCommissionCurrCode", Value = pCommissionCutoffOrg, PromptUser = false });
                            rptForeign_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTryRun", Value = pTryRunMode == "Y" ? Lang.txtForPreview : "", PromptUser = false });
                            rptForeign_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCommLocation", Value = pCommissionCutoffOrg == "" ? "" : Lang.txtPaidByMacau, PromptUser = false });
                            rptForeign_Old.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pShowTypeName", Value = _currShowType == "A" ? Lang.txtChipTypeA : Lang.txtChipTypeB, PromptUser = false });


                            if (_mthEndLst.Count() > 0) {
                                foreach (var item in _mthEndLst) {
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

                            if (_mthEndDtlLst.Count() > 0) {
                                foreach (var item in _mthEndDtlLst) {
                                    item.wC_Roll = item.wC_Roll == 0 ? null : item.wC_Roll / 10000;
                                    item.wS_Roll = item.wS_Roll == 0 ? null : item.wS_Roll / 10000;
                                    item.wI_Roll = item.wI_Roll == 0 ? null : item.wI_Roll / 10000;
                                    item.wCI_Roll = item.wCI_Roll == 0 ? null : item.wCI_Roll / 10000;
                                    item.wTOTIOU_Roll = item.wTOTIOU_Roll == 0 ? null : item.wTOTIOU_Roll / 10000;
                                    item.wDOWN_Roll = item.wDOWN_Roll == 0 ? null : item.wDOWN_Roll / 10000;
                                    item.wCI_CommToComp = item.wCI_CommToComp == 0 ? null : -1 * item.wCI_CommToComp;
                                }
                            }


                            rptForeign_Old.SetParam(_mthEndLst, pYearMth, _langCode, langDict);
                            rptForeign_Old.DataSource = _mthEndLst;

                            Bitmap _watermarkForeign = new Bitmap(1000, 800);
                            Graphics _gForeign = Graphics.FromImage(_watermarkForeign);
                            StringFormat _strFormatForeign = new StringFormat();
                            _strFormatForeign.Alignment = StringAlignment.Center;
                            _strFormatForeign.LineAlignment = StringAlignment.Center;
                            _g.DrawString(pWatermark, new Font("Tahoma", 120), Brushes.LightGray, new RectangleF(0, 0, 1000, 800), _strFormatForeign);
                            rotateImage(_watermarkForeign, 45);

                            if (!string.IsNullOrEmpty(pWatermark)) rptSalarySummary_V2.Watermark = _watermarkForeign;
                            rptForeign_Old.Run(false);


                            rptSalarySummary_V2.Document.Pages.AddRange(rptForeign_Old.Document.Pages);


                        }

                    }
                    if (_currShowType == "A") {
                        //_currShowType = "B";
                        //goto LoopHandle;
                    }
                }

                // **********************************************************************************************************************
                // BPlay commission details
                List<GetBPlayCommissionDtlResult> _bPlayCommLst = new List<GetBPlayCommissionDtlResult>();
                _bPlayCommLst = _info.GetBPlayCommissionDtl(pYearMth, pAgentCodeIns, pTryRunMode);
                if (_bPlayCommLst.Any()) {

                    AtRptBPlayCommissionDtl rptBPlayCommissionDtl = new AtRptBPlayCommissionDtl();
                    foreach (var item in _bPlayCommLst) {
                        item.wRolling = item.wRolling == 0 ? null : item.wRolling / 10000;
                        item.wSettleCommission = item.wSettleCommission == 0 ? null : item.wSettleCommission / 10000;
                    }
                    rptBPlayCommissionDtl.DataSource = _bPlayCommLst;

                    if (!string.IsNullOrEmpty(pWatermark)) rptBPlayCommissionDtl.Watermark = _watermark;
                    rptBPlayCommissionDtl.Run(false);

                    rptSalarySummary_V2.Document.Pages.AddRange(rptBPlayCommissionDtl.Document.Pages);
                }



                // **********************************************************************************************************************
                // Include Summary Downline Detail
                AtRptSalarySummaryDownDtl_V2 rptSalarySummaryDownDtl = new AtRptSalarySummaryDownDtl_V2();
                if (pIsIncludeSummaryDownDtl == "Y") {
                    //List<spqGetCounterRollInfoResult> _RollDataLst = _wcf.GetCounterRollInfo(pCompNo, pCageCodeIn, pDate, pShift, pLineGrp).Distinct(new RollInfoComparer()).OrderBy(x => x.rAgentCode).ToList();
                    var _downDtlList = (from record in _monthEndDtlLst
                                        group record by new { record.wLocationGrp, record.wCurrCode, record.wSettleLevel, record.wDnAgentCode_Display } into temp
                                        select new GetMthEndRpt_V2Result() {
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
                    //__langList = _info.GetRptLang(_langCode, "rSalarySummaryDnDtl").ToList();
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

                    //rptSalarySummaryDownDtl.SetParam(_monthEndDtlLst);
                    rptSalarySummaryDownDtl.SetLang(pYearMth, _langCode, langDict);
                    rptSalarySummaryDownDtl.SetRegion(_locGrpLst.ToList());
                    rptSalarySummaryDownDtl.DataSource = _downDtlList;

                    rptSalarySummaryDownDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = pYearMth.Substring(0, 4), PromptUser = false });
                    rptSalarySummaryDownDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = pYearMth.Substring(4, 2), PromptUser = false });
                    rptSalarySummaryDownDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = pLangCode == "en-GB" ? __compGroupEName : __compGroupName, PromptUser = false });
                    if (!string.IsNullOrEmpty(pWatermark)) rptSalarySummaryDownDtl.Watermark = _watermark;
                    rptSalarySummaryDownDtl.Run(false);

                    rptSalarySummary_V2.Document.Pages.AddRange(rptSalarySummaryDownDtl.Document.Pages);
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
                                                pShowReturn, "N", pLineGrp, pLocationGrpDtl, "N").ToList<GetRptFoodDrinkBFResult>();
                    }

                    if (_lst.Count > 0) {
                        if (pCompNo == 0)
                            pCompaniesStr = Lang.CompanyGroup;
                        //else if (_info.GetRptCompanyList(pCompNo).Any())
                        //    pCompaniesStr = string.Join(",", _info.GetRptCompanyList(pCompNo).Select(q => q.wCName).ToArray<string>());
                        else {
                            var _rt = new RequestModels.Report.GetCageNameList_ByCageNoListRt();
                            _rt.pCageCodeIn = pCageCodeIn;
                            _rt.pLang = pLangCode;

                            pCompaniesStr = _info.GetCageNameList_ByCageNoList(_rt).FirstOrDefault().CageName;

                        }
                        char[] _ALChars = "DEFGHI".ToCharArray();

                        AtRptSalarySummaryFoodDrinkBF_V2 rptSalarySummaryFoodDrinkBF = new AtRptSalarySummaryFoodDrinkBF_V2();

                        // MultiLang                   
                        __langList = _info.GetRptLang(_langCode, "rFoodDrinkBF").ToList();
                        rptSalarySummaryFoodDrinkBF.SetLang(pYearMth, _langCode, __langList);
                        rptSalarySummaryFoodDrinkBF.SetRegion(_locGrpLst.ToList());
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
                        rptSalarySummary_V2.Document.Pages.AddRange(rptSalarySummaryFoodDrinkBF.Document.Pages);
                    }
                    //** FoodDrank End
                }

                // **********************************************************************************************************************
                //** Marker Report
                if (pIsIncludeMarkerRpt == "Y") {
                    NameValueCollection _queryString = new NameValueCollection();
                    _queryString.Add("pAgentCodeIn", pAgentCodeIns);
                    //_queryString.Add("pCompanies", string.Join(",", _info.GetRptCompanyList(0, pLocationGrp, "A").Select(q => q.wCompNo).ToArray<int>()));
                    _queryString.Add("pCompanies", string.Join(",", _info.GetRptCageList(0, "", "A").Select(q => q.wCageCodeIn).ToArray<string>()));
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


                    Document _doc = ExportAtRptMarkerReport(_queryString, false);
                    if (!_doc.Equals(new Document())) {
                        rptSalarySummary_V2.Document.Pages.AddRange(_doc.Pages);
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
                        GetRptAgentResult _mAgent = _info.GetAgentByCodeIn(pAgentCodeIns).FirstOrDefault();
                        string _AgentCode_Display;
                        string _wCName;

                        _AgentCode_Display = _mAgent.wAgentCode_Display;
                        _wCName = _mAgent.wCName;

                        // MultiLang
                        //_langCode = _wcf.GetWrittenLangByAgentCodeIn(_mAgent.wAgentCodeIn);

                        __langList = _info.GetRptLang(_langCode, "rMthEndExpenseTran").ToList();

                        AtRptExpenseBF_Sum rptExpenseBF_Sum = new AtRptExpenseBF_Sum();
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCodeIn", Value = pAgentCodeIns, PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = pYearMth.Substring(0, 4), PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = pYearMth.Substring(4, 2), PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLineGrp", Value = pLineGrp, PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pUpAgentCode_Display", Value = _AgentCode_Display, PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pUpCName", Value = _wCName, PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = pLangCode == "en-GB" ? __compMainShortEName : __compMainShortName, PromptUser = false });

                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });


                        List<GetRptLangResult> _langLst = _info.GetRptLang(_langCode, "rExpenseBFDownLineSum");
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
                        AddLangDict("tbTotBalAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotBalAmt", Lang.txtSum, "rExpenseBFDownLineSum"));                  //總和



                        rptExpenseBF_Sum.DataSource = _ExpenseBF_SumLst;

                        //rptExpenseBF_Sum.SetParam(__langList, _langCode);
                        rptExpenseBF_Sum.SetParam(langDict, _langCode);

                        rptExpenseBF_Sum.Run(false);
                        rptSalarySummary_V2.Document.Pages.AddRange(rptExpenseBF_Sum.Document.Pages);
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
                        //    _rptMthEndExpenseLst = _wcf.GetRptMthEndExpense(pLocationGrp, pAgentCodeIns, _year, _month, pTryRunMode).ToList<spqGetRptMthEndExpenseResult>();
                        //} else {
                        //    _rptMthEndExpenseLst2 = _wcf.GetRptMthEndExpense2(pLocationGrp, pAgentCodeIns, _year, _month, pTryRunMode).ToList<spqGetRptMthEndExpense2Result>();
                        //}
                    }

                    if (_rptMthEndExpenseDtlLocGrpLst.Count > 0) {
                        GetRptAgentResult _mAgent = _info.GetAgentByCodeIn(pAgentCodeIns).FirstOrDefault();
                        string _AgentCode_Display;
                        string _wCName;

                        _AgentCode_Display = _mAgent.wAgentCode_Display;
                        _wCName = _mAgent.wCName;

                        // MultiLang
                        #region MultiLang
                        //_langCode = _wcf.GetWrittenLangByAgentCodeIn(_mAgent.wAgentCodeIn);

                        __langList = _info.GetRptLang(_langCode, "rMthEndExpenseTran").ToList();

                        //戶口消費總結
                        string _txtTitle = GetRptTranslatedCode(_langCode, "txtTitle", Lang.typerMthEndExpenseTran_Core, "rMthEndExpenseTran");
                        string _txtPrintDate = GetRptTranslatedCode(_langCode, "txtPrintDate", Lang.txtPrintDate);
                        string _txtLocation = GetRptTranslatedCode(_langCode, "txtLocation", Lang.txtArea);
                        string _txtCurrCode = GetRptTranslatedCode(_langCode, "txtCurrCode", Lang.txtCurrency);
                        string _txtDateFrom = GetRptTranslatedCode(_langCode, "txtDateFrom", Lang.wDate + Lang.txtFr, "rMthEndExpenseTran");
                        string _txtDateTo = GetRptTranslatedCode(_langCode, "txtDateTo", Lang.txtTo, "rMthEndExpenseTran");
                        string _txtAgentCode = GetRptTranslatedCode(_langCode, "txtAgentCode", Lang.wAgentCName, "rMthEndExpenseTran");
                        string _txtAgentCName = GetRptTranslatedCode(_langCode, "txtAgentCName", Lang.txtAccName, "rMthEndExpenseTran");
                        /*
                        string _txtDate = GetRptTranslatedCode(_langCode, "txtDate", Lang.date);
                        string _txtExpGroup = GetRptTranslatedCode(_langCode, "txtExpGroup", Lang.txtExpGroup, "rMthEndExpenseTran");
                        string _txtCageName = GetRptTranslatedCode(_langCode, "txtCageName", Lang.txtRptCage, "rMthEndExpenseTran");
                        string _txtExpType = GetRptTranslatedCode(_langCode, "txtExpType", Lang.wTypeCode, "rMthEndExpenseTran");
                        string _txtRemark = GetRptTranslatedCode(_langCode, "txtRemark", Lang.wRemark);
                        string _txtQty = GetRptTranslatedCode(_langCode, "txtQty", Lang.wUnit, "rMthEndExpenseTran");
                        string _txtPrice = GetRptTranslatedCode(_langCode, "txtPrice", Lang.wPrice, "rMthEndExpenseTran");
                         */
                        string _txtTotAmount = GetRptTranslatedCode(_langCode, "txtTotAmount", Lang.wAmount, "rMthEndExpenseTran");
                        string _txtTotExpense = GetRptTranslatedCode(_langCode, "txtTotExpense", Lang.txtTtl + Lang.mExpense, "rMthEndExpenseTran");
                        string _txtOverSpentRemark = GetRptTranslatedCode(_langCode, "txtOverSpentRemark", Lang.txtMsgOverSpentExpRem, "rMthEndExpenseTran");
                        /*
                        string _txtOverSpentExp = GetRptTranslatedCode(_langCode, "txtOverSpentExp", Lang.txtExceedExp, "rMthEndExpenseTran");
                        string _txtExpiredExp = GetRptTranslatedCode(_langCode, "txtExpiredExp", Lang.txtIOUExpired + Lang.mExpense, "rMthEndExpenseTran");
                        string _txtAmtShouldPaid = GetRptTranslatedCode(_langCode, "txtAmtShouldPaid", Lang.txtTotalShort + Lang.txtMthEndExpense.Replace(":", ""), "rMthEndExpenseTran");
                        string _txtBonusPoint = GetRptTranslatedCode(_langCode, "txtBonusPoint", Lang.txtBonusPoint, "rMthEndExpenseTran");
                        string _txtBFBonusPoint = GetRptTranslatedCode(_langCode, "txtBFBonusPoint", Lang.txtBFBonusPoint, "rMthEndExpenseTran");
                        string _txtBonusPointThisMth = GetRptTranslatedCode(_langCode, "txtBonusPointThisMth", Lang.txtBonusPointThisMth, "rMthEndExpenseTran");
                        string _txtTotBonusPoint = GetRptTranslatedCode(_langCode, "txtTotBonusPoint", Lang.txtTotBonusPoint, "rMthEndExpenseTran");
                        string _txtSumExpense = GetRptTranslatedCode(_langCode, "txtSumExpense", Lang.mExpense + Lang.txtTotalNum, "rMthEndExpenseTran");
                        string _txtCardExpense = GetRptTranslatedCode(_langCode, "txtCardExpense", Lang.txtCardExp, "rMthEndExpenseTran");
                        string _txtExpBal = GetRptTranslatedCode(_langCode, "txtExpBal", Lang.txtMthEndForeignShare.Replace(":", ""), "rMthEndExpenseTran");
                        string _txtExpDueDate = GetRptTranslatedCode(_langCode, "txtExpDueDate", Lang.wDueDate, "rMthEndExpenseTran");
                        string _txtWynnGrp = GetRptTranslatedCode(_langCode, "txtWynnGrp", Lang.txtRptWynnGrp);
                        string _txtCommonGrp = GetRptTranslatedCode(_langCode, "txtCommonGrp", Lang.txtRptCommonGrp);
                         */
                        string _txtUpdBy = GetRptTranslatedCode(_langCode, "txtUpdBy", Lang.wUpdBy);
                        string _txtPageNo = GetRptTranslatedCode(_langCode, "txtPage", Lang.wPrtPage);
                        #endregion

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

                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPromotion", Value = _info.GetRptExpensePromotion(), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCodeIn", Value = pAgentCodeIns, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pFrmDate", Value = _rptMthEndExpenseDtlLst.FirstOrDefault().wFrmDate.Value.ToString(ConstantString.STR_DATE), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pToDate", Value = _rptMthEndExpenseDtlLst.FirstOrDefault().wToDate.Value.ToString(ConstantString.STR_DATE), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLineGrp", Value = pLineGrp, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = _AgentCode_Display, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = _wCName, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = pLangCode == "en-GB" ? __compMainShortEName : __compMainShortName, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() {
                                    Key = "pPrtDateTime",
                                    Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE),
                                    PromptUser = false
                                });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLocationName", Value = _info.GetMCompanyLocationCNameByLocationGrp(_tmpLocGrp, pLangCode), PromptUser = false });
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
                                /*
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtDate", Value = _txtDate, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtExpGroup", Value = _txtExpGroup, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtCageName", Value = _txtCageName, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtExpType", Value = _txtExpType, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtRemark", Value = _txtRemark, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtQty", Value = _txtQty, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtPrice", Value = _txtPrice, PromptUser = false });
                                 */
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtTotAmount", Value = _txtTotAmount, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtTotExpense", Value = _txtTotExpense, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtOverSpentRemark", Value = _txtOverSpentRemark, PromptUser = false });
                                /*
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtOverSpentExp", Value = _txtOverSpentExp, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtExpiredExp", Value = _txtExpiredExp, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtAmtShouldPaid", Value = _txtAmtShouldPaid, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtBonusPoint", Value = _txtBonusPoint, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtBFBonusPoint", Value = _txtBFBonusPoint, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtBonusPointThisMth", Value = _txtBonusPointThisMth, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtTotBonusPoint", Value = _txtTotBonusPoint, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtSumExpense", Value = _txtSumExpense, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtCardExpense", Value = _txtCardExpense, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtExpBal", Value = _txtExpBal, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtExpDueDate", Value = _txtExpDueDate, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtWynnGrp", Value = _txtWynnGrp, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtCommonGrp", Value = _txtCommonGrp, PromptUser = false });
                                 */
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtUpdBy", Value = _txtUpdBy, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtPage", Value = _txtPageNo, PromptUser = false });

                                _rptMthEndExpenseTran.SetParam(_rptMthEndExpenseLst, langDict, _langCode);
                                _rptMthEndExpenseTran.DataSource = _rptMthEndExpenseDtlLst;
                                _rptMthEndExpenseTran.Run(false);
                                rptSalarySummary_V2.Document.Pages.AddRange(_rptMthEndExpenseTran.Document.Pages);
                            } else {
                                string _payExpense = string.Empty;
                                string _sharePoint = string.Empty;
                                string _nonSharePoint = string.Empty;
                                if (_rptMthEndExpenseLst2.FirstOrDefault().wLocationGrp == "mac01") {
                                    _payExpense = Lang.txtMthEndExpense + _rptMthEndExpenseLst2.FirstOrDefault().wTtlPayExpense.ToString("#,##0.####");
                                    _sharePoint = Lang.txtMthEndShare + _rptMthEndExpenseLst2.FirstOrDefault().wBalPointShare.Value.ToString("#,##0.####");
                                    _nonSharePoint = Lang.txtMthEndNonShare + _rptMthEndExpenseLst2.FirstOrDefault().wBalPointNonShare.Value.ToString("#,##0.####");
                                } else {
                                    _payExpense = Lang.txtMthEndExpense + _rptMthEndExpenseLst2.FirstOrDefault().wTtlPayExpense.ToString("#,##0.####");
                                    _sharePoint = Lang.txtMthEndForeignShare + _rptMthEndExpenseLst2.FirstOrDefault().wBalPointShare.Value.ToString("#,##0.####");
                                }
                                AtRptMthEndExpenseTran2 _rptMthEndExpenseTran = new AtRptMthEndExpenseTran2();

                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCodeIn", Value = pAgentCodeIns, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pFrmDate", Value = _rptMthEndExpenseDtlLst.FirstOrDefault().wFrmDate.Value.ToString(ConstantString.STR_DATE), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pToDate", Value = _rptMthEndExpenseDtlLst.FirstOrDefault().wToDate.Value.ToString(ConstantString.STR_DATE), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLineGrp", Value = pLineGrp, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = _AgentCode_Display, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = _wCName, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = pLangCode == "en-GB" ? __compMainShortEName : __compMainShortName, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() {
                                    Key = "pPrtDateTime",
                                    Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE),
                                    PromptUser = false
                                });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLocationName", Value = _info.GetMCompanyLocationCNameByLocationGrp(_tmpLocGrp, pLangCode), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurrCode", Value = _info.GetCurrCodeLocationGrp(_tmpLocGrp), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pUpdByCName", Value = _info.GetVwUsrCName(pUpdBy), PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPayExpense", Value = _payExpense, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pBalShare", Value = _sharePoint, PromptUser = false });
                                _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pBalNonShare", Value = _nonSharePoint, PromptUser = false });
                                _rptMthEndExpenseTran.SetParam(_rptMthEndExpenseLst2);
                                _rptMthEndExpenseTran.DataSource = _rptMthEndExpenseDtlLst;
                                _rptMthEndExpenseTran.Run(false);
                                rptSalarySummary_V2.Document.Pages.AddRange(_rptMthEndExpenseTran.Document.Pages);
                            }
                        }



                    }
                }
                return ExportPDF(rptSalarySummary_V2.Document);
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
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = pLangCode == "en-GB" ? __compGroupEName : __compGroupName, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurrCode", Value = pCurrCode, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurrCodeName", Value = pCurrCodeName, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCommissionCutoff", Value = pCommissionCutoffPaid, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCommissionRemark", Value = pCommissionRemark, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pExpenseRemark", Value = pExpenseRemark, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pOrgExpenseRemark", Value = pOrgExpenseRemark, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pExpenseFxRateRemark", Value = pExpenseFxRateRemark, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLocationName", Value = pLocationName, PromptUser = false });
                rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = pLangCode == "en-GB" ? __compMainShortEName : __compMainShortName, PromptUser = false });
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
                    rptSalarySummaryDownDtl.DataSource = _downDtlList;
                    rptSalarySummaryDownDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = pYearMth.Substring(0, 4), PromptUser = false });
                    rptSalarySummaryDownDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = pYearMth.Substring(4, 2), PromptUser = false });
                    rptSalarySummaryDownDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = pLangCode == "en-GB" ? __compGroupEName : __compGroupName, PromptUser = false });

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
                            //var comStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                            //if (!string.IsNullOrEmpty(comStr)) pCompaniesStr = comStr;
                            var _rt = new RequestModels.Report.GetCageNameList_ByCageNoListRt();
                            _rt.pCageCodeIn = pCageCodeIn;
                            _rt.pLang = pLangCode;

                            pCompaniesStr = _info.GetCageNameList_ByCageNoList(_rt).FirstOrDefault().CageName;
                        }
                        char[] _ALChars = "DEFGHI".ToCharArray();
                        string _remark = (pLineGrp.ToUpper() != "Q" && pLocationGrp != "mac01") ? Lang.txtExpStatement : "";

                        AtRptSalarySummaryFoodDrinkBF_V2 rptSalarySummaryFoodDrinkBF = new AtRptSalarySummaryFoodDrinkBF_V2();

                        // MultiLang                   
                        __langList = _info.GetRptLang(pLangCode, "rFoodDrinkBF").ToList();
                        rptSalarySummaryFoodDrinkBF.SetLang(pYearMth, pLangCode, __langList);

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
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = pLangCode == "en-GB" ? __compMainShortEName : __compMainShortName, PromptUser = false });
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
        private Document ExportAtRptMarkerReport(NameValueCollection _valCollect, Boolean export = true) {
            string pAgentCodeIn = "";
            string pIOUType = "";
            string pSearchType = "";
            string pShowSubLevel = "";
            string pShowOverDueOnly = "";
            string pAgentSubLevelCName = "";
            string pShowLevel = "";
            string pShowLineGrp = "";
            string pIncludeOthLineGrp = "";
            string pLocation = "";
            string pLocationName = "";
            string pLocationGrp = "";
            int? pOverDueDays = null;

            if (_valCollect["pAgentCodeIn"] is string) pAgentCodeIn = _valCollect["pAgentCodeIn"].ToString();
            if (_valCollect["pCompanies"] is string) pCompanies = _valCollect["pCompanies"].ToString();
            if (__valCollect["pCages"] is string) pCages = __valCollect["pCages"].ToString();
            if (_valCollect["pShowAll"] is string) pShowAll = _valCollect["pShowAll"].ToString();
            if (_valCollect["pShowReturn"] is string) pShowReturn = _valCollect["pShowReturn"].ToString();
            if (_valCollect["pRefNo"] is string) pRefNo = _valCollect["pRefNo"].ToString();
            if (_valCollect["pSettleDate"] is string) DateTime.TryParse(_valCollect["pSettleDate"].ToString(), out pSettleDate);
            if (_valCollect["pLineGrp"] is string) pLineGrp = _valCollect["pLineGrp"].ToString();
            if (_valCollect["pIOUType"] is string) pIOUType = _valCollect["pIOUType"].ToString();
            if (_valCollect["pSearchType"] is string) pSearchType = _valCollect["pSearchType"].ToString();
            if (_valCollect["pShowSubLevel"] is string) pShowSubLevel = _valCollect["pShowSubLevel"].ToString();
            if (_valCollect["pShift"] is string) pShift = _valCollect["pShift"].ToString();
            if (_valCollect["pShowOverDueOnly"] is string) pShowOverDueOnly = _valCollect["pShowOverDueOnly"].ToString();
            if (_valCollect["pAgentSubLevelCName"] is string) pAgentSubLevelCName = _valCollect["pAgentSubLevelCName"].ToString();
            if (_valCollect["pShowLevel"] is string) pShowLevel = _valCollect["pShowLevel"].ToString();
            if (_valCollect["pShowLineGrp"] is string) pShowLineGrp = _valCollect["pShowLineGrp"].ToString();
            if (_valCollect["pIncludeOthLineGrp"] is string) pIncludeOthLineGrp = _valCollect["pIncludeOthLineGrp"].ToString();
            if (_valCollect["pOverDueDays"] is string && _valCollect["pOverDueDays"].ToString() != "") pOverDueDays = Convert.ToInt16(_valCollect["pOverDueDays"].ToString());
            if (__valCollect["pKioskType"] is string) pKioskType = __valCollect["pKioskType"].ToString();
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();

            //For display
            string pAgentID = "";
            string pAgentCName = "";
            if (_valCollect["pAgentID"] is string) pAgentID = _valCollect["pAgentID"].ToString();
            if (_valCollect["pAgentCName"] is string) pAgentCName = _valCollect["pAgentCName"].ToString();

            __showReturn = pShowReturn;

            // MultiLang
            //string _langCode = _wcf.GetWrittenLangByAgentCodeIn(pAgentCodeIn);
            string _langCode = pLangCode;

            __langList = _info.GetRptLang(_langCode, "rMarkerReport").ToList();

            string _txtCompanyGroup = GetRptTranslatedCode(_langCode, "txtCompanyGroup", Lang.CompanyGroup, "rMarkerReport");
            string _txtTitle = GetRptTranslatedCode(_langCode, "txtTitle", Lang.typeRMARKERRPT_Report, "rMarkerReport");
            string _txtVisible = GetRptTranslatedCode(_langCode, "txtVisible", Lang.visible, "rMarkerReport");
            /*
            string _txtOutstandingAmt = GetRptTranslatedCode(_langCode, "txtOutstandingAmt", "rMarkerReport"); if (string.IsNullOrEmpty(_txtOutstandingAmt)) _txtOutstandingAmt = Lang.txtOutstandingAmt;
            string _txtCompletedAmt = GetRptTranslatedCode(_langCode, "txtCompletedAmt", "rMarkerReport"); if (string.IsNullOrEmpty(_txtCompletedAmt)) _txtCompletedAmt = Lang.txtCompletedAmt;
             */
            string _txtShowOutstandingAmt = GetRptTranslatedCode(_langCode, "txtShowOutstandingAmt", Lang.visible + Lang.txtOutstandingAmt, "rMarkerReport");
            string _txtShowCompletedAmt = GetRptTranslatedCode(_langCode, "txtShowCompletedAmt", Lang.visible + Lang.global_optMarker_C, "rMarkerReport");
            string _txtAgentCodeInRoll = GetRptTranslatedCode(_langCode, "txtAgentCodeInRoll", Lang.wAgentCodeInRoll, "rMarkerReport");
            string _txtIOUTranType_S = GetRptTranslatedCode(_langCode, "txtIOUTranType_S", Lang.global_txtRollTypeCodeCaptital, "rMarkerReport");
            string _txtIOUTranType_I = GetRptTranslatedCode(_langCode, "txtIOUTranType_I", Lang.txtTranGroupI, "rMarkerReport");
            string _txtIOUTranType_CI = GetRptTranslatedCode(_langCode, "txtIOUTranType_CI", Lang.txtComIOU, "rMarkerReport");
            string _txtShowOne = GetRptTranslatedCode(_langCode, "txtShowOne", Lang.global_txtStanda, "rMarkerReport");
            string _txtUnderAgentNameShow = GetRptTranslatedCode(_langCode, "txtUnderAgentNameShow", Lang.global_txtNameShow, "rMarkerReport");
            string _txtUnderAgentNameHidden = GetRptTranslatedCode(_langCode, "txtUnderAgentNameHidden", Lang.global_txtNameHidden, "rMarkerReport");
            //string _txtShowCurrentPeriod = GetRptTranslatedCode(_langCode, "txtShowCurrentPeriod", "rMarkerReport"); if (string.IsNullOrEmpty(_txtShowCurrentPeriod)) _txtShowCurrentPeriod = Lang.txtShowCurrentPeriod;
            string _txtAll = GetRptTranslatedCode(_langCode, "txtAll", Lang.All, "rMarkerReport");
            string _txtHidden = GetRptTranslatedCode(_langCode, "txtHidden", Lang.hidden, "rMarkerReport");
            string _txtIncludePartner = GetRptTranslatedCode(_langCode, "txtIncludePartner", Lang.txtIncludePartner, "rMarkerReport");
            string _txtNoRecord = GetRptTranslatedCode(_langCode, "txtNoRecord", Lang.txtMsgNoRecord, "rMarkerReport");
            string _txtLocation = GetRptTranslatedCode(_langCode, "txtLocation", Lang.txtArea, "rMarkerReport");
            string _txtDate = GetRptTranslatedCode(_langCode, "txtDate", Lang.wDate, "rMarkerReport");
            string _txtRefNo = GetRptTranslatedCode(_langCode, "txtRefNo", Lang.wRefNo, "rMarkerReport");
            string _txtBorrower = GetRptTranslatedCode(_langCode, "txtBorrower", Lang.wBorrower, "rMarkerReport");
            string _txtDueDate = GetRptTranslatedCode(_langCode, "txtDueDate", Lang.txtDueDate, "rMarkerReport");
            string _txtPassedDay = GetRptTranslatedCode(_langCode, "txtPassedDay", Lang.txtNumOfDay, "rMarkerReport");
            string _txtAmount = GetRptTranslatedCode(_langCode, "txtAmount", Lang.txtMarkerAmount, "rMarkerReport");
            string _txtOutstanding = GetRptTranslatedCode(_langCode, "txtOutstanding", Lang.global_txtOutstanding, "rMarkerReport");
            string _txtRemark = GetRptTranslatedCode(_langCode, "txtRemark", Lang.wRemark, "rMarkerReport");
            string _txtUpdBy = GetRptTranslatedCode(_langCode, "txtUpdBy", Lang.wUpdBy, "rMarkerReport");
            string _txtCutOffDate = GetRptTranslatedCode(_langCode, "txtCutOffDate", Lang.txtCutOffDate, "rMarkerReport");
            string _txtPrintDate = GetRptTranslatedCode(_langCode, "txtPrintDate", Lang.txtPrintDate, "rMarkerReport");
            string _txtPrintLocation = GetRptTranslatedCode(_langCode, "txtPrintLocation", Lang.txtRptPrintLocation, "rMarkerReport");
            string _txtPageNo = GetRptTranslatedCode(_langCode, "txtPage", Lang.wPrtPage, "rMarkerReport");
            string _txtLevel = GetRptTranslatedCode(_langCode, "txtLevel", Lang.global_txtLevel, "rMarkerReport");
            string _txtLineGrp = GetRptTranslatedCode(_langCode, "txtLineGrp", Lang.txtLineGrp, "rMarkerReport");
            string _txtAgent = GetRptTranslatedCode(_langCode, "txtAccount", Lang.mAgent, "rMarkerReport");
            string _txtUse10KBased = GetRptTranslatedCode(_langCode, "txtUse10KBased", Lang.txtUse10KBased, "rMarkerReport");
            string _txtTotAmount = GetRptTranslatedCode(_langCode, "txtTotAmount", Lang.wAmount, "rMarkerReport");
            string _txtCompany = GetRptTranslatedCode(_langCode, "txtCompany", Lang.txtCompany, "rMarkerReport");
            string _txtCurrCode = GetRptTranslatedCode(_langCode, "txtCurrCode", Lang.txtCurrency, "rMarkerReport");

            //CH 現金
            //CC 現金碼
            //IOU 借貸
            //O 未歸還
            //C 已歸還

            //pShowAllString = Lang.visible + ((pSearchType == "O") ? Lang.txtOutstandingAmt : (pSearchType == "C") ? Lang.txtCompletedAmt : "");
            pShowAllString = ((pSearchType == "O") ? _txtShowOutstandingAmt : (pSearchType == "C") ? _txtShowCompletedAmt : "");
            //+"及"+ ((pIOUType.Equals("Y")) ? "" : "不") + Lang.visible + "歸還資料";

            List<GetRptMarkerResult> _markerDataLst = _info.GetMarkerReport(pAgentCodeIn, "N", pSearchType, pShowSubLevel, pCompanies, pCages, pRefNo, pSettleDate, pShift, pLineGrp, pShowLevel,
                                                                                 pShowOverDueOnly, pShowLineGrp, pIncludeOthLineGrp, pOverDueDays, pType, string.Empty);


            foreach (GetRptMarkerResult _r in _markerDataLst) {
                if (pShowSubLevel == "N") {
                    if (_r.wAgentRoll != null && _r.wAgentRoll != "") {
                        //_r.wAgentRoll = " /" + Lang.wAgentCodeInRoll + ": " + _r.wAgentRoll + "(" + _r.wAgentRollCName + ")";
                        _r.wAgentRoll = " /" + _txtAgentCodeInRoll + ": " + _r.wAgentRoll + "(" + _r.wAgentRollCName + ")";
                    }
                } else {
                    _r.wAgentRoll = "";
                }

                _r.wAgentCode = System.String.Format("{0} ({1})", _r.wAgentCode_Display, _r.wAgentCName) + _r.wAgentRoll;

                //_r.wTranGroup = ((_r.wTranGroup == "S") ? Lang.txtTranGroupS : (_r.wTranGroup == "I") ? Lang.txtTranGroupI : (_r.wTranGroup == "CI") ? Lang.txtTranGroupCI : _r.wTranGroup);
                _r.wTranGroup = ((_r.wTranGroup == "S") ? _txtIOUTranType_S : (_r.wTranGroup == "I") ? _txtIOUTranType_I : (_r.wTranGroup == "CI") ? _txtIOUTranType_CI : _r.wTranGroup);
            }

            int[] _compNoAry = { };
            try {
                //if (pCompanies.IndexOf(',') >= 0) {
                //    _compNoAry = StringArrayToIntArray(pCompanies.Split(','));
                //    int _length = _compNoAry.Length;
                //    List<Data.DataContext.StaticSysContext.GetCompanyResult> _compLst = _info.GetRptCompanyList(0).ToList();
                //    if (_compLst.Where(q => _compNoAry.Contains(q.wCompNo) || _length == 0).Any()) {
                //        if (pLangCode == "en-GB")
                //            pCompaniesStr = string.Join(",", _compLst.Where(q => _compNoAry.Contains(q.wCompNo) || _length == 0).Select(q => q.wEName).ToArray<string>());
                //        else
                //            pCompaniesStr = string.Join(",", _compLst.Where(q => _compNoAry.Contains(q.wCompNo) || _length == 0).Select(q => q.wCName).ToArray<string>());

                //    }
                //} else {
                //    if (string.IsNullOrEmpty(pCompanies)) {
                //        pCompaniesStr = string.Empty;
                //    } else {
                //        int.TryParse(pCompanies, out pCompNo);
                //        if (_info.GetRptCompanyList(pCompNo, "", "A").Select(q => q.wCName).Any()) {
                //            if (pLangCode == "en-GB")
                //                pCompaniesStr = string.Join(",", _info.GetRptCompanyList(pCompNo, "", "A").Select(q => q.wEName).ToArray<string>());
                //            else
                //                pCompaniesStr = string.Join(",", _info.GetRptCompanyList(pCompNo, "", "A").Select(q => q.wCName).ToArray<string>());
                //        }
                //    }
                //}

                var _rt = new RequestModels.Report.GetCageNameList_ByCageNoListRt();
                _rt.pCageCodeIn = pCages;
                _rt.pLang = pLangCode;

                pCompaniesStr = _info.GetCageNameList_ByCageNoList(_rt).FirstOrDefault().CageName;

            } catch (Exception ex) {
                //SysUtil.WriteEvtLog("error", "ActiveReport-rMarkerReport pCompaniesStr", ex);
                AcsUtils.WriteEvtLog(ex.Message, ex);
            }
            List<GetRptMarkerResult> _recDefaultLstMain = _markerDataLst.Where(q => q.wTranType == "SO" || q.wTranType == "IO" || q.wTranType == "CIO" || q.wTranType == "PO").ToList();

            string pShowSubLevelCName = "";
            if (_markerDataLst.Count() > 0) {
                switch (pShowSubLevel) {
                    case "N":
                        //pShowSubLevelCName = Lang.txtShowOne;
                        pShowSubLevelCName = _txtShowOne;
                        break;
                    case "Y":
                        //pShowSubLevelCName = Lang.txtUnderAgentNameShow;
                        pShowSubLevelCName = _txtUnderAgentNameShow;
                        break;
                    case "G":
                        //pShowSubLevelCName = Lang.txtUnderAgentNameHidden;
                        pShowSubLevelCName = _txtUnderAgentNameHidden;
                        break;
                }
                //
                var _Currlst = from q in _recDefaultLstMain
                               group q.wCurrCode
                               by new { q.wCurrCode };

                AtRptMarker rptMarkerFinal = new AtRptMarker();
                List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, "rMarkerReport");
                langDict = new Dictionary<string, string>();
                AddLangDict("txtTitle", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitle", Lang.typeMARKERRPT_ReportGrp, "rMarkerReport"));           //借款貸現況表
                AddLangDict("txtCutOffDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCutOffDate", Lang.txtCutOffDate, "rMarkerReport"));           //截數日
                AddLangDict("txtPrintDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintDate", Lang.txtPrintDate, "rMarkerReport"));        //列印日期
                AddLangDict("txtLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLocation", Lang.txtArea, "rMarkerReport"));                 //地區
                AddLangDict("txtCurrCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCurrCode", Lang.wCurrCode, "rMarkerReport"));             //貨幣
                AddLangDict("txtPrintLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintLocation", Lang.txtRptPrintLocation, "rMarkerReport")); //列印地點
                AddLangDict("txtLevel", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLevel", Lang.global_txtLevel, "rMarkerReport"));             //層
                AddLangDict("txtLineGrp", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLineGrp", Lang.global_txtLineGrp, "rMarkerReport"));       //組別
                AddLangDict("txtPage", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPage", Lang.wPrtPage, "rMarkerReport"));                      //頁數
                AddLangDict("txtCompany", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompany", Lang.global_txtComp, "rMarkerReport"));          //公司
                AddLangDict("txtUse10KBased", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUse10KBased", Lang.txtUse10KBased, "rMarkerReport"));  //銀碼以(萬)為單位
                AddLangDict("txtDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDate", Lang.wDate, "rMarkerReport"));                         //日期
                AddLangDict("txtRefNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRefNo", Lang.wRefNo, "rMarkerReport"));                      //單號
                AddLangDict("txtBorrower", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBorrower", Lang.global_txtBorrower, "rMarkerReport"));    //借款人
                AddLangDict("txtDueDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDueDate", Lang.txtDueDate, "rMarkerReport"));              //到期日
                AddLangDict("txtPassedDay", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPassedDay", Lang.wDaysPassed, "rMarkerReport"));         //已簽天數
                AddLangDict("txtAmount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAmount", Lang.txtMarkerAmount, "rMarkerReport"));//借貸額
                AddLangDict("txtOutstanding", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtOutstanding", Lang.global_txtOutstanding, "rMarkerReport"));//未歸還額
                AddLangDict("txtRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRemark", Lang.global_txtRemark, "rMarkerReport"));          //備註
                AddLangDict("txtUpdBy", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUpdBy", Lang.global_txtUpdBy, "rMarkerReport"));             //經手人
                AddLangDict("txtAccount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccount", Lang.txtAgentCode, "rMarkerReport"));            //戶口
                AddLangDict("txtTotAmount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotAmount", Lang.wSumAmount, "rMarkerReport"));          //總額            --
                AddLangDict("txtIOUTranType_CI", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOUTranType_CI", Lang.global_txtRollTypeCodeCIOU, "rMarkerReport"));          //公司U
                AddLangDict("txtIOUTranType_S", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOUTranType_S", Lang.txtSO, "rMarkerReport"));             //股本
                AddLangDict("txtTranGroupI", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTranGroupI", Lang.txtTranGroupI, "rMarkerReport"));            //IOU
                AddLangDict("txtTranGroupCI", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTranGroupCI", Lang.txtComIOU, "rMarkerReport"));          //公司IOU 
                AddLangDict("txtAgentCodeInRoll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentCodeInRoll", Lang.wAgentCodeInRoll, "rMarkerReport")); //轉碼戶口
                AddLangDict("txtShowOne", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtShowOne", Lang.global_txtStanda, "rMarkerReport"));            //單一
                AddLangDict("txtUnderAgentNameShow", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUnderAgentNameShow", Lang.global_txtNameShow, "rMarkerReport"));          //包括下線(顯示下線名) 
                AddLangDict("txtUnderAgentNameHidden", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUnderAgentNameHidden", Lang.global_txtNameHidden, "rMarkerReport")); //包括下線(不顯示下線名)
                AddLangDict("txtAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.global_txtAll, "rMarkerReport")); //所有
                AddLangDict("txtVisible", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtVisible", Lang.txtDisplay, "rMarkerReport")); //顯示            
                AddLangDict("txtHidden", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtHidden", Lang.txtHidden, "rMarkerReport")); //隱藏
                AddLangDict("txtIncludePartner", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIncludePartner", Lang.txtIncludePartner, "rMarkerReport")); //包括外柜數         
                AddLangDict("txtShowOutstandingAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtShowOutstandingAmt", Lang.txtDisplay + Lang.global_optMarker_O, "rMarkerReport")); //顯示未歸還
                AddLangDict("txtShowCompletedAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtShowCompletedAmt", Lang.txtDisplay + Lang.global_optMarker_C, "rMarkerReport")); //顯示已歸還  
                AddLangDict("txtSelectAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSelectAll", Lang.global_txtSelectAll, "rMarkerReport"));
                AddLangDict("txtMacau", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtMacau", Lang.txtMacau, "rMarkerReport"));
                AddLangDict("txtPhilippines", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPhilippines", Lang.txtPhilippines, "rMarkerReport"));
                AddLangDict("txtAustralia", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAustralia", Lang.txtAustralia, "rMarkerReport"));
                AddLangDict("txtKorea", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtKorea", Lang.txtKorea, "rMarkerReport"));
                AddLangDict("txtUnitedStates", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUnitedStates", Lang.txtUnitedStates, "rMarkerReport"));
                AddLangDict("txtItaly", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtItaly", Lang.txtItaly, "rMarkerReport"));
                AddLangDict("txtCambodia", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCambodia", Lang.txtCambodia, "rMarkerReport"));
                AddLangDict("txtMalaysia", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtMalaysia", Lang.txtMalaysia, "rMarkerReport"));
                AddLangDict("txtVietnam", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtVietnam", Lang.txtVietnam, "rMarkerReport"));
                AddLangDict("txtSingapore", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSingapore", Lang.txtSingapore, "rMarkerReport"));
                AddLangDict("txtCzechRepublic", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCzechRepublic", Lang.txtCzechRepublic, "rMarkerReport"));

                if (pLangCode == "en-GB") {
                    if (pLocation == "")   // Select All
                        pLocationName = langDict["txtSelectAll"];
                    else {
                        pLocationName = _info.GetRptLookUpList(pShowLineGrp, "COUNTRY", pLocation, "Y").FirstOrDefault().wDescr ?? pLocationName;
                    }
                }

                foreach (var _Curr in _Currlst) {
                    string _currCode = _Curr.Key.wCurrCode;
                    List<GetRptMarkerResult> _lst = _recDefaultLstMain.Where(q => q.wCurrCode == _currCode).ToList();
                    AtRptMarker rptMarker = new AtRptMarker();
                    rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = pLangCode == "en-GB" ? __compGroupEName : __compGroupName, PromptUser = false });
                    rptMarker.SetParam(_markerDataLst.Where(q => q.wCurrCode == _currCode).ToList(), langDict, _langCode);
                    if (!__isMacauTime) {
                        foreach (GetRptMarkerResult _rec in _lst) {
                            if (_rec.wCurDateTime != null) {
                                _rec.wCurDateTime = ((DateTime)_rec.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                                ((DateTime)_rec.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCurDateTime)) ? 1 : 0);
                            }
                        }
                    }
                    rptMarker.DataSource = _lst;
                    try {
                        //rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCodeIns", Value = (pAgentID == "") ? Lang.All : (pAgentCName + "(" + pAgentID + ")"), PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtTitle", Value = _txtTitle, PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCodeIns", Value = (pAgentID == "") ? _txtAll : (pAgentCName + "(" + pAgentID + ")"), PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompanies", Value = pCompaniesStr, PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pShowAll", Value = pShowAllString, PromptUser = false });
                        //rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pShowReturn", Value = pShowReturn == "Y" ? Lang.visible : Lang.hidden, PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pShowReturn", Value = pShowReturn == "Y" ? _txtVisible : _txtHidden, PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pSettleDate", Value = pSettleDate.ToString(ConstantString.STR_DATE), PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pSubReportHidden", Value = (pShowReturn == "Y") ? "false" : "true", PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pShowLevel", Value = pAgentSubLevelCName + '/' + pShowSubLevelCName, PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pShowLineGrp", Value = pShowLineGrp, PromptUser = false });
                        //rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pIncludeOthLineGrp", Value = (pIncludeOthLineGrp == "Y") ? "(" + Lang.txtIncludePartner + ")" : "", PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pIncludeOthLineGrp", Value = (pIncludeOthLineGrp == "Y") ? "(" + _txtIncludePartner + ")" : "", PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLocationName", Value = pLocationName, PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurrCode", Value = _currCode, PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = pLangCode == "en-GB" ? __compMainShortEName : __compMainShortName, PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtLocation", Value = _txtLocation, PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtDate", Value = _txtDate, PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtRefNo", Value = _txtRefNo, PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtBorrower", Value = _txtBorrower, PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtDueDate", Value = _txtDueDate, PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtPassedDate", Value = _txtPassedDay, PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtAmount", Value = _txtAmount, PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtOutstanding", Value = _txtOutstanding, PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtRemark", Value = _txtRemark, PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtUpdBy", Value = _txtUpdBy, PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtCutOffDate", Value = _txtCutOffDate, PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtPrintDate", Value = _txtPrintDate, PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtPrintLocation", Value = _txtPrintLocation, PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtPageNo", Value = _txtPageNo, PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtLevel", Value = _txtLevel, PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtLineGrp", Value = _txtLineGrp, PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtAgent", Value = _txtAgent, PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtUse10KBased", Value = _txtUse10KBased, PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtTotAmount", Value = _txtTotAmount, PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtCompany", Value = _txtCompany, PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtAll", Value = _txtAll, PromptUser = false });
                        rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTxtCurrCode", Value = _txtCurrCode, PromptUser = false });
                    } catch (Exception ex) {
                        //SysUtil.WriteEvtLog("error", "ActiveReport-rMarkerReport add Param", ex);
                        AcsUtils.WriteEvtLog(ex.Message, ex);
                    }

                    rptMarker.Run(false);
                    rptMarkerFinal.Document.Pages.AddRange(rptMarker.Document.Pages);
                }
                if (export) {
                    ExportPDF(rptMarkerFinal.Document);
                } else {
                    return rptMarkerFinal.Document;
                }
            } else {
                //if (export) {
                Document _rtn = new Document();
                return _rtn;
                //}
            }

            return new Document();
        }
        private string GetRptTranslatedCode(string pLang, string pFieldName, string pDefaultValue, string pType = "GLOBAL") {
            string _rtn = string.Empty;
            _rtn = pDefaultValue;
            if (__langList.Count() > 0) {
                if (__langList.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && pType == q.wType).Any()) {
                    _rtn = __langList.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && pType == q.wType).FirstOrDefault().wValue;
                } else if (__langList.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && q.wType == "GLOBAL").Any()) {
                    _rtn = __langList.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && q.wType == "GLOBAL").FirstOrDefault().wValue;
                }
            }
            // prevent : char in the db, add in coding
            if (!string.IsNullOrEmpty(_rtn)) {
                _rtn = _rtn.TrimEnd(':', ' ', '：');
            }
            return _rtn;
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
