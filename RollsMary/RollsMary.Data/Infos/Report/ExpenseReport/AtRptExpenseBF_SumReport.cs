using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.ReportTemplate.ActiveReport;
using RollsMary.Share.Resources;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 下線欠前消費報表
    /// ExportAtRptExpenseBF_Sum
    /// </summary>
    public class AtRptExpenseBF_SumReport : BaseActiveReport, IActiveReport {

        public AtRptExpenseBF_SumReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();

            try {
                //** ExpenseBF_Sum start
                var _info = new ReportInfo();
                List<GetRptExpenseBF_SumResult> _ExpenseBF_SumLst = new List<GetRptExpenseBF_SumResult>();

                if (pYearMth != "" && pYearMth.Length == 6) {
                    string _year = pYearMth.Substring(0, 4);
                    string _month = pYearMth.Substring(4, 2);
                    DateTime _yearMonthDt = new DateTime(Convert.ToInt32(_year), Convert.ToInt32(_month), 1);
                    //_yearMonthDt = _yearMonthDt.AddMonths(1);
                    _year = _yearMonthDt.Year.ToString();
                    _month = _yearMonthDt.Month.ToString("00");

                    _ExpenseBF_SumLst = _info.GetExpenseBF_Sum(pAgentCodeIn, _year, _month, pLineGrp, pLocationGrp);
                }

                if (_ExpenseBF_SumLst.Count > 0) {
                    string _langCode = pLangCode;
                    var _langList = _info.GetRptLang(_langCode, "rMthEndExpenseTran").ToList();

                    var _mAgent = _info.GetAgentByCodeIn(pAgentCodeIn).FirstOrDefault();
                    string _AgentCode_Display;
                    string _wCName;

                    _AgentCode_Display = _mAgent.wAgentCode_Display;
                    _wCName = _mAgent.wCName;

                    var _Currlst = from q in _ExpenseBF_SumLst
                                   group q.wCurrCode
                                   by new { q.wCurrCode };

                    AtRptExpenseBF_Sum rptExpenseBF_SumFinal = new AtRptExpenseBF_Sum();
                    foreach (var _Curr in _Currlst) {
                        List<GetRptExpenseBF_SumResult> _lst = _ExpenseBF_SumLst.Where(q => q.wCurrCode == _Curr.Key.wCurrCode).ToList();
                        AtRptExpenseBF_Sum rptExpenseBF_Sum = new AtRptExpenseBF_Sum();
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCodeIn", Value = pAgentCodeIn, PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = pYearMth.Substring(0, 4), PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = pYearMth.Substring(4, 2), PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLineGrp", Value = pLineGrp, PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pUpAgentCode_Display", Value = _AgentCode_Display, PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pUpCName", Value = _wCName, PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
                        rptExpenseBF_Sum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });

                        List<GetRptLangResult> _langLst = _info.GetRptLang(_langCode, "rExpenseBFDownLineSum");
                        langDict = new Dictionary<string, string>();
                        AddLangDict("txtTitle", _info.GetRptTranslatedCode(_langLst, _langCode, "txtTitle", Lang.typeREXPENSEBFSUMRPT_Report, "rExpenseBFDownLineSum"));    //下線欠前消費報表
                        AddLangDict("txtWarning", _info.GetRptTranslatedCode(_langLst, _langCode, "txtWarning", Lang.txtWarningExpense, "rExpenseBFDownLineSum"));          // **下線消費欠款必需由上線承擔
                        AddLangDict("txtYearMth", _info.GetRptTranslatedCode(_langLst, _langCode, "txtYearMth", Lang.wMontly, "rExpenseBFDownLineSum"));                    //月份:
                        AddLangDict("txtPrtDate", _info.GetRptTranslatedCode(_langLst, _langCode, "txtPrtDate", Lang.txtPrintDate, "rExpenseBFDownLineSum"));                 // 列印日期:
                        AddLangDict("txtPrintedSite", _info.GetRptTranslatedCode(_langLst, _langCode, "txtPrintedSite", Lang.txtPrintLocation, "rExpenseBFDownLineSum"));         // 列印地點
                        AddLangDict("txtPage", _info.GetRptTranslatedCode(_langLst, _langCode, "txtPage", Lang.wPrtPage, "rExpenseBFDownLineSum"));                         //頁數:
                        AddLangDict("txtAgentCode", _info.GetRptTranslatedCode(_langLst, _langCode, "txtAgentCode", Lang.txtAgentCode, "rExpenseBFDownLineSum"));           // 戶口
                        AddLangDict("txtAgentName", _info.GetRptTranslatedCode(_langLst, _langCode, "txtAgentName", Lang.txtAgentName, "rExpenseBFDownLineSum"));           //名稱
                        AddLangDict("txtCurrCode", _info.GetRptTranslatedCode(_langLst, _langCode, "txtCurrCode", Lang.wCurrCode, "rExpenseBFDownLineSum"));                // 貨幣
                        AddLangDict("txtInAmt", _info.GetRptTranslatedCode(_langLst, _langCode, "txtInAmt", Lang.txtBFExpenseWithDnAgent, "rExpenseBFDownLineSum"));        // 欠前消費(包下線)
                        AddLangDict("txtTotSetAmt", _info.GetRptTranslatedCode(_langLst, _langCode, "txtTotSetAmt", Lang.txtShowSettle, "rExpenseBFDownLineSum"));              //已歸還
                        AddLangDict("txtCurBalAmt", _info.GetRptTranslatedCode(_langLst, _langCode, "txtCurBalAmt", Lang.wCurExpRemain, "rExpenseBFDownLineSum"));          // 當月新增欠費
                        AddLangDict("txtBalAmt", _info.GetRptTranslatedCode(_langLst, _langCode, "txtBalAmt", Lang.wTotExpRemain, "rExpenseBFDownLineSum"));                // 欠費總數
                        AddLangDict("txtExpYearMth", _info.GetRptTranslatedCode(_langLst, _langCode, "txtExpYearMth", Lang.wBFExpByMth, "rExpenseBFDownLineSum"));          // 欠費月份
                        AddLangDict("txtTotBalAmt", _info.GetRptTranslatedCode(_langLst, _langCode, "txtTotBalAmt", Lang.txtSum, "rExpenseBFDownLineSum"));                  //總和


                        rptExpenseBF_Sum.DataSource = _lst;
                        //rptExpenseBF_Sum.SetParam(_langList, _langCode);
                        rptExpenseBF_Sum.SetParam(langDict, _langCode);
                        rptExpenseBF_Sum.Run(false);
                        rptExpenseBF_SumFinal.Document.Pages.AddRange(rptExpenseBF_Sum.Document.Pages);
                    }
                    return ExportPDF(rptExpenseBF_SumFinal.Document);
                }
                else {
                    PrintNotRecord();
                    return EmptyPDFDocument;
                }
            }
            catch (Exception ex) {
                //Response.Write(ex.Message);
                AcsUtils.ActiveReportLogAndThrowException(ex.Message, ex);
                return EmptyPDFDocument;
            }
        }
    }
}