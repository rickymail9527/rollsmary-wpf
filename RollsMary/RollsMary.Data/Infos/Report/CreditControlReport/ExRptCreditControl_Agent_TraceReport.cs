using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 信貸監控個人報表
    /// ExRptCreditControl_Agent_TraceReport
    /// </summary>
    public class ExRptCreditControl_Agent_TraceReport : BaseExcelReport, IExcelReport {

        private string _agentTree, _agentDisplay;
        private GetRptCreditControl_SummaryResult _summary;

        public ExRptCreditControl_Agent_TraceReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        //public byte[] ExportPDFReport() {




        //    if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
        //    //var subRptList = new List<DataDynamics.ActiveReports.ActiveReport>(6); 
        //    //subRptList.Add(new AtRptCreditControl_Sub_AgentData());
        //    //subRptList.Add(new AtRptCreditControl_Sub_ContactPersonData());
        //    //subRptList.Add(new AtRptCreditControl_Sub_IOUOutstandingData());
        //    //subRptList.Add(new AtRptCreditControl_Sub_AgentIOUReturnData());
        //    //subRptList.Add(new AtRptCreditControl_Sub_ContactHistoryData());
        //    //subRptList.Add(new AtRptCreditControl_Sub_DocumentData());


        //    var _info = new ReportInfo();


        //    var s1 = _info.GetCreditControlAgentList(pAgentCodeIn);
        //    var s2 = _info.GetCreditControlAgentContactPerson(pAgentCodeIn);
        //    var s3 = _info.GetCreditControlAgentIOUOutstanding(pAgentCodeIn);
        //    var s4 = _info.GetCreditControlAgentIOUReturn(pAgentCodeIn);
        //    var s5 = _info.GetCreditControlAgentContactHistory(pAgentCodeIn);
        //    var s6 = _info.GetCreditControlAgentDocument(pAgentCodeIn);
        //    foreach (var item in s1) {
        //        item.wCreditAmt /= Utils.AmtBase();
        //        item.wCapitalAmt /= Utils.AmtBase();
        //        item.wMthInterestAmt /= Utils.AmtBase();
        //        item.wCreditCapitalAmt /= Utils.AmtBase();
        //        item.wHoldChipAmtHKD /= Utils.AmtBase();
        //    }
        //    foreach (var item in s2) {
        //        item.wAuthIdentity = RollsMary.Share.Global.OptionLst.AuthIdentityLst.Options.Where(x => x.Key == item.wAuthIdentity).Select(x => x.Title).FirstOrDefault();
        //    }
        //    foreach (var item in s3) {
        //        item.wBadDebt = item.wBadDebt == 'Y' ? 'V' : ' ';
        //        item.wMType = RollsMary.Share.Global.OptionLst.IOUTypeLst.Options.Where(x => x.Key == item.wMType).Select(x => x.Title).FirstOrDefault();
        //        item.wTranType = RollsMary.Share.Global.OptionLst.IOUTranTypeLst.Options_All.Where(x => x.Key == item.wTranType).Select(x => x.Title).FirstOrDefault();
        //        item.wCurrCode = StaticSysInfo.mCurrency.Where(x => x.wCurrCode == item.wCurrCode).Select(x => x.wCName).FirstOrDefault();
        //        item.wAmount /= Utils.AmtBase();
        //        item.wPenalty /= Utils.AmtBase();
        //        item.wOutstanding /= Utils.AmtBase();
        //    }
        //    foreach (var item in s4) {
        //        item.wMType = RollsMary.Share.Global.OptionLst.IOUTypeLst.Options.Where(x => x.Key == item.wMType).Select(x => x.Title).FirstOrDefault();
        //        item.wTranType = RollsMary.Share.Global.OptionLst.IOUTranTypeLst.Options_All.Where(x => x.Key == item.wTranType).Select(x => x.Title).FirstOrDefault();
        //        item.wCurrCode = StaticSysInfo.mCurrency.Where(x => x.wCurrCode == item.wCurrCode).Select(x => x.wCName).FirstOrDefault();
        //        item.wAmount /= Utils.AmtBase();
        //        item.wRtnAmount /= Utils.AmtBase();
        //        item.wPenaltyRtnAmount /= Utils.AmtBase();
        //        item.wOutStanding /= Utils.AmtBase();
        //        item.wReturnType = RollsMary.Share.Global.OptionLst.IOUReturnTypeOptLst.Options.Where(x => x.Key == item.wReturnType).Select(x => x.Title).FirstOrDefault();
        //    }
        //    foreach (var item in s5) {
        //        item.wType = RollsMary.Share.Global.OptionLst.CreidtControlContactsV2TypeLst.Options.Where(x => x.Key == item.wType).Select(x => x.Title).FirstOrDefault();
        //    }
        //    var sources = new List<object>() { s1,s2,s3,s4,s5,s6 };

        //    //AtRptCreditControl_Agent_Trace rpt_cb = new AtRptCreditControl_Agent_Trace(subRptList, sources);
        //    rpt_cb.DataSource = sources;

        //    var agent = _info.GetAgentByCodeIn(pAgentCodeIn).FirstOrDefault();
        //    if (agent != null) {
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgent", Value = String.Format("{0} {1}", agent.wAgentCode_Display, agent.wCName), PromptUser = false });
        //    }
        //    var summary = _info.GetRptCreditControl_Summary(pAgentCodeIn).FirstOrDefault();
        //    if (summary != null) {
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wAmountHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wAmountHKD ?? 0) / Utils.AmtBase()), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wOverdueHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wOverdueHKD ?? 0) / Utils.AmtBase()), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wAlmostDueHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wAlmostDueHKD ?? 0) / Utils.AmtBase()), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wAmountHKD_Sub", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wAmountHKD_Sub ?? 0) / Utils.AmtBase()), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wOverdueHKD_Sub", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wAlmostDueHKD_Sub ?? 0) / Utils.AmtBase()), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wAlmostDueHKD_Sub", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wAmountHKD ?? 0) / Utils.AmtBase()), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wDayPassed", Value = String.Format("{0:#,##0;(#,##0)}", summary.wDayPassed), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wIOUCount", Value = String.Format("{0:#,##0;(#,##0)}", summary.wIOUCount), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wOverdueCount", Value = String.Format("{0:#,##0;(#,##0)}", summary.wOverdueCount), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wDailyPenalty", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wDailyPenalty ?? 0) / Utils.AmtBase()), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wDailyPenalty_Sub", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wDailyPenalty_Sub ?? 0) / Utils.AmtBase()), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wIOUPenaltyHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wIOUPenaltyHKD ?? 0) / Utils.AmtBase()), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wIOUPenaltyHKD_Sub", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wIOUPenaltyHKD_Sub ?? 0) / Utils.AmtBase()), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wHoldChipAmtHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wHoldChipAmtHKD ?? 0) / Utils.AmtBase()), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wStoreCashChipHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wStoreCashChipHKD ?? 0) / Utils.AmtBase()), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wStoreChipHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wStoreChipHKD ?? 0) / Utils.AmtBase()), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wMthInterestAmtHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wMthInterestAmtHKD ?? 0) / Utils.AmtBase()), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wOutStandingCommAmt", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wOutStandingCommAmt ?? 0) / Utils.AmtBase()), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wCapitalAmt", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wCapitalAmt ?? 0) / Utils.AmtBase()), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wCreditAmt", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wCreditAmt ?? 0) / Utils.AmtBase()), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wCreditCapitalAmt", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wCreditCapitalAmt ?? 0) / Utils.AmtBase()), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wMasterCasinoCreditAmt", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wMasterCasinoCreditAmt ?? 0) / Utils.AmtBase()), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wCreditExpDay", Value = String.Format("{0:#,##0;(#,##0)}", summary.wCreditExpDay ?? 0), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wOverdueAmtPc", Value = String.Format("{0:#,##0.00;(#,##0.00)}%", summary.wOverdueAmtPc), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wOverdueOrderPc", Value = String.Format("{0:#,##0.00;(#,##0.00)}%", summary.wOverdueOrderPc), PromptUser = false });
        //    }
        //    else {
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wAmountHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wOverdueHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wAlmostDueHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wAmountHKD_Sub", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wOverdueHKD_Sub", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wAlmostDueHKD_Sub", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wDayPassed", Value = String.Format("{0:#,##0;(#,##0)}", 0), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wIOUCount", Value = String.Format("{0:#,##0;(#,##0)}", 0), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wOverdueCount", Value = String.Format("{0:#,##0;(#,##0)}", 0), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wDailyPenalty", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wDailyPenalty_Sub", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wIOUPenaltyHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wIOUPenaltyHKD_Sub", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wHoldChipAmtHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wStoreCashChipHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wStoreChipHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wMthInterestAmtHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wOutStandingCommAmt", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wCapitalAmt", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wCreditAmt", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wCreditCapitalAmt", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wMasterCasinoCreditAmt", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wCreditExpDay", Value = String.Format("{0:#,##0;(#,##0)}", 0), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wOverdueAmtPc", Value = String.Format("{0:#,##0.00;(#,##0.00)}%", 0), PromptUser = false });
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wOverdueOrderPc", Value = String.Format("{0:#,##0.00;(#,##0.00)}%", 0), PromptUser = false });
        //    }

        //    var tree = _info.GetAgentTree(pAgentCodeIn).ToList();
        //    if (tree != null && tree.Count > 0) {
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wAgentTree", Value = String.Join(" > ", tree.Select(x => x.wAgentCode_Old)), PromptUser = false });
        //    }
        //    else {
        //        rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wAgentTree", Value = "", PromptUser = false });
        //    }


        //    //rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pDate", Value = pDate.ToString(ConstantString.STR_DATE), PromptUser = false });

        //    //rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLineGrp", Value = pLineGrp, PromptUser = false });
        //    //rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pShift", Value = pShift, PromptUser = false });
        //    //rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });
        //    rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
        //    rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });

        //    rpt_cb.Run(false);

        //    return ExportPDF(rpt_cb.Document);
        //    //}
        //    //else
        //    //{
        //    //    PrintNotRecord();
        //    //}
        //}

        public byte[] ExportExcelReport() {
            try {

                string _template4Path = __currDirectory + "ExcelTemplate\\RptCreditControl_Agent_TraceReport.xlsx";
                __excel.LoadXlsx(_template4Path, XlsxOptions.None);
                ReportInfo _info = new ReportInfo();

                langDict = new Dictionary<string, string>();
                if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
                if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();

                List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, "rCreditControlAgentTraceReport");
                AddLangDict("txtTitle", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitle", Lang.typeRCREDITCONTROL_AGENT_TRACE_RPT_Report, "rCreditControlAgentTraceReport"));     //信貸監控個人報表                                    
                AddLangDict("txtCreditAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCreditAmt", Lang.txtCredit, "rCreditControlAgentTraceReport"));                             //信貸額
                AddLangDict("txtShareCredit10k", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtShareCredit10k", Lang.txtShowShareCredit, "rCreditControlAgentTraceReport"));          //股本(萬)
                AddLangDict("wMthInterestAmt10k", _info.GetRptTranslatedCode(_langLst, pLangCode, "wMthInterestAmt10k", Lang.wMthInterestAmt, "rCreditControlAgentTraceReport"));           //月息(萬)
                AddLangDict("txtMarkerAmount10K", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtMarkerAmount10K", Lang.txtMarkerAmount10K, "rCreditControlAgentTraceReport"));        //借貸額(萬)
                AddLangDict("txtUMarkerAmount10K", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUMarkerAmount10K", Lang.txtUMarkerAmount10K, "rCreditControlAgentTraceReport"));     //U信貸額(萬)
                AddLangDict("wFreezeAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "wFreezeAmt", Lang.wFreezeAmt, "rCreditControlAgentTraceReport"));                                //凍結(萬)
                AddLangDict("txtContactPerson", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtContactPerson", Lang.txtContactPerson, "rCreditControlAgentTraceReport"));              //聯絡人
                AddLangDict("global_txtCName", _info.GetRptTranslatedCode(_langLst, pLangCode, "global_txtCName", Lang.global_txtCName, "rCreditControlAgentTraceReport"));                 //中文姓名
                AddLangDict("wIdentity", _info.GetRptTranslatedCode(_langLst, pLangCode, "wIdentity", Lang.wIdentity, "rCreditControlAgentTraceReport"));                                   //身份
                AddLangDict("global_txtLanguage", _info.GetRptTranslatedCode(_langLst, pLangCode, "global_txtLanguage", Lang.global_txtLanguage, "rCreditControlAgentTraceReport"));        //語言
                AddLangDict("global_txtTel", _info.GetRptTranslatedCode(_langLst, pLangCode, "global_txtTel", Lang.global_txtTel, "rCreditControlAgentTraceReport"));                       //電話
                AddLangDict("txtGrpMarker", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtGrpMarker", Lang.txtGrpMarker, "rCreditControlAgentTraceReport"));                          //貸款
                AddLangDict("global_txtBadDebt", _info.GetRptTranslatedCode(_langLst, pLangCode, "global_txtBadDebt", Lang.global_txtBadDebt, "rCreditControlAgentTraceReport"));           //壞帳
                AddLangDict("wType", _info.GetRptTranslatedCode(_langLst, pLangCode, "wType", Lang.wType, "rCreditControlAgentTraceReport"));                                               //種類
                AddLangDict("wTranType", _info.GetRptTranslatedCode(_langLst, pLangCode, "wTranType", Lang.wTranType, "rCreditControlAgentTraceReport"));                                   //類型
                AddLangDict("wDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "wDate", Lang.wDate, "rCreditControlAgentTraceReport"));                                               //日期
                AddLangDict("wRefNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "wRefNo", Lang.wRefNo, "rCreditControlAgentTraceReport"));                                            //單號
                AddLangDict("global_txtAgent", _info.GetRptTranslatedCode(_langLst, pLangCode, "global_txtAgent", Lang.global_txtAgent, "rCreditControlAgentTraceReport"));                 //戶口
                AddLangDict("global_txtBorrower", _info.GetRptTranslatedCode(_langLst, pLangCode, "global_txtBorrower", Lang.global_txtBorrower, "rCreditControlAgentTraceReport"));        //借款人
                AddLangDict("global_txtCurrCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "global_txtCurrCode", Lang.global_txtCurrCode, "rCreditControlAgentTraceReport"));        //貨幣
                AddLangDict("txtAmount10k", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAmount10k", Lang.txtAmount10k, "rCreditControlAgentTraceReport"));                          //全額(萬)
                AddLangDict("txtPenalty", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPenalty", Lang.txtPenalty, "rCreditControlAgentTraceReport"));                                //罰息
                AddLangDict("wPendingAmount", _info.GetRptTranslatedCode(_langLst, pLangCode, "wPendingAmount", Lang.wPendingAmount, "rCreditControlAgentTraceReport"));                    //倘欠(萬)
                AddLangDict("wDaysPassed", _info.GetRptTranslatedCode(_langLst, pLangCode, "wDaysPassed", Lang.wDaysPassed, "rCreditControlAgentTraceReport"));                             //已簽天數
                AddLangDict("wLastSettleDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "wLastSettleDate", Lang.wLastSettleDate, "rCreditControlAgentTraceReport"));                 //最後還款日期
                AddLangDict("txtReturnRecords", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtReturnRecords", Lang.txtReturnRecords, "rCreditControlAgentTraceReport"));              //還款記錄
                AddLangDict("txtIOUReturn_10K", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOUReturn_10K", Lang.txtIOUReturn_10K, "rCreditControlAgentTraceReport"));              //還款(萬)
                AddLangDict("txtReturnInterest10k", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtReturnInterest10k", Lang.txtReturnInterest10k, "rCreditControlAgentTraceReport"));  //還息(萬)
                AddLangDict("wReturnType", _info.GetRptTranslatedCode(_langLst, pLangCode, "wReturnType", Lang.wReturnType, "rCreditControlAgentTraceReport"));                             //歸還類
                AddLangDict("txtContactRecord", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtContactRecord", Lang.txtContactRecord, "rCreditControlAgentTraceReport"));              //聯絡記錄
                AddLangDict("wContactDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "wContactDate", Lang.wContactDate, "rCreditControlAgentTraceReport"));                          //聯絡日期
                AddLangDict("wContactPerson", _info.GetRptTranslatedCode(_langLst, pLangCode, "wContactPerson", Lang.wContactPerson, "rCreditControlAgentTraceReport"));                    //接洽
                AddLangDict("wContactMethod", _info.GetRptTranslatedCode(_langLst, pLangCode, "wContactMethod", Lang.wContactMethod, "rCreditControlAgentTraceReport"));                    //聯絡方式
                AddLangDict("wResponse", _info.GetRptTranslatedCode(_langLst, pLangCode, "wResponse", Lang.wResponse, "rCreditControlAgentTraceReport"));                                   //回應
                AddLangDict("wSolution", _info.GetRptTranslatedCode(_langLst, pLangCode, "wSolution", Lang.wSolution, "rCreditControlAgentTraceReport"));                                   //方案
                AddLangDict("global_txtRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "global_txtRemark", Lang.global_txtRemark, "rCreditControlAgentTraceReport"));              //備註
                AddLangDict("txtSolutionExpDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSolutionExpDate", Lang.txtSolutionExpDate, "rCreditControlAgentTraceReport"));        //方案到期日
                AddLangDict("wFollowDateTime", _info.GetRptTranslatedCode(_langLst, pLangCode, "wFollowDateTime", Lang.wFollowDateTime, "rCreditControlAgentTraceReport"));                 //跟進日期
                AddLangDict("txtAppointmentDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAppointmentDate", Lang.txtAppointmentDate, "rCreditControlAgentTraceReport"));        //約見日期
                AddLangDict("wLabel", _info.GetRptTranslatedCode(_langLst, pLangCode, "wLabel", Lang.wLabel, "rCreditControlAgentTraceReport"));                                            //標籤
                AddLangDict("wAttachFile", _info.GetRptTranslatedCode(_langLst, pLangCode, "wAttachFile", Lang.wAttachFile, "rCreditControlAgentTraceReport"));                             //附件
                AddLangDict("txtDownLineOverDue10k", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDownLineOverDue10k", Lang.txtDownLineOverDue10k, "rCreditControlAgentTraceReport"));
                AddLangDict("txtDownLineAlmostOverDue10k", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDownLineAlmostOverDue10k", Lang.txtDownLineAlmostOverDue10k, "rCreditControlAgentTraceReport"));
                AddLangDict("txtDailyPenaltyAdd10k", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDailyPenaltyAdd10k", Lang.txtDailyPenaltyAdd10k, "rCreditControlAgentTraceReport"));
                AddLangDict("txtDownlineDailyPenaltyAdd10k", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDownlineDailyPenaltyAdd10k", Lang.txtDownlineDailyPenaltyAdd10k, "rCreditControlAgentTraceReport"));
                AddLangDict("txtShowShareCredit", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtShowShareCredit", Lang.txtShowShareCredit, "rCreditControlAgentTraceReport"));

                AddLangDict("txtPrintDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintDate", Lang.txtPrintDate, "rCreditControlAgentTraceReport"));                          //列印日期
                AddLangDict("txtRptPrintLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRptPrintLocation", Lang.txtRptPrintLocation, "rCreditControlAgentTraceReport"));     //列印地點
                AddLangDict("txtAmountOverdue10k", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAmountOverdue10k", Lang.txtAmountOverdue10k, "rCreditControlAgentTraceReport"));     //過期數(萬)
                AddLangDict("txtAmountAlmostOverdue10k", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAmountAlmostOverdue10k", Lang.txtAmountAlmostOverdue10k, "rCreditControlAgentTraceReport"));    //到期數(萬)
                AddLangDict("txtDownLineAmount10k", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDownLineAmount10k", Lang.txtDownLineAmount10k, "rCreditControlAgentTraceReport"));         //到期數(萬)
                AddLangDict("txtNumOfMarker", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNumOfMarker", Lang.txtNumOfMarker, "rCreditControlAgentTraceReport"));              //到期數(萬)
                AddLangDict("txtLongestOverdueDays", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLongestOverdueDays", Lang.txtLongestOverdueDays, "rCreditControlAgentTraceReport"));              //到期數(萬)
                AddLangDict("txtNumOfOverdue", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNumOfOverdue", Lang.txtNumOfOverdue, "rCreditControlAgentTraceReport"));                 //到期數(萬)
                AddLangDict("txtPenaltyInterest", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPenaltyInterest", Lang.txtPenaltyInterest, "rCreditControlAgentTraceReport"));              //到期數(萬)
                AddLangDict("txtDownlinePenaltyInterest10k", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDownlinePenaltyInterest10k", Lang.txtDownlinePenaltyInterest10k, "rCreditControlAgentTraceReport"));              //到期數(萬)
                AddLangDict("txtFreezeAmount10k", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtFreezeAmount10k", Lang.txtFreezeAmount10k, "rCreditControlAgentTraceReport"));              //到期數(萬)

                AddLangDict("global_txtChipTranTypeB_10K", _info.GetRptTranslatedCode(_langLst, pLangCode, "global_txtChipTranTypeB_10K", Lang.global_txtChipTranTypeB_10K, "rCreditControlAgentTraceReport"));              //到期數(萬)
                AddLangDict("wIAmount_10k", _info.GetRptTranslatedCode(_langLst, pLangCode, "wIAmount_10k", Lang.wIAmount_10k, "rCreditControlAgentTraceReport"));              //到期數(萬)
                AddLangDict("txtMthInterestBill10k", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtMthInterestBill10k", Lang.txtMthInterestBill10k, "rCreditControlAgentTraceReport"));              //到期數(萬)
                AddLangDict("txtOutstandingCommission", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtOutstandingCommission", Lang.txtOutstandingCommission, "rCreditControlAgentTraceReport"));              //到期數(萬)
                AddLangDict("global_txt10k", _info.GetRptTranslatedCode(_langLst, pLangCode, "global_txt10k", Lang.global_txt10k, "rCreditControlAgentTraceReport"));              //到期數(萬)
                AddLangDict("txtRemainCreditDay", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRemainCreditDay", Lang.txtRemainCreditDay, "rCreditControlAgentTraceReport"));              //到期數(萬)
                AddLangDict("wCreditAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "wCreditAmt", Lang.wCreditAmt, "rCreditControlAgentTraceReport"));              //到期數(萬)
                AddLangDict("txtMasterCasinoCreditAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtMasterCasinoCreditAmt", Lang.txtMasterCasinoCreditAmt, "rCreditControlAgentTraceReport"));              //到期數(萬)
                AddLangDict("txtOverdueAmtpercent", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtOverdueAmtpercent", Lang.txtOverdueAmtpercent, "rCreditControlAgentTraceReport"));              //到期數(萬)
                AddLangDict("txtOverdueOrderpercent", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtOverdueOrderpercent", Lang.txtOverdueOrderpercent, "rCreditControlAgentTraceReport"));              //到期數(萬)
                AddLangDict("txtAssetsRecord", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAssetsRecord", Lang.txtAssetsRecord, "rCreditControlAgentTraceReport"));              //到期數(萬)


                var tree = _info.GetAgentTree(pAgentCodeIn).ToList();
                _agentTree = (tree != null && tree.Count > 0) ? String.Join(" > ", tree.Select(x => x.wAgentCode_Old)) : string.Empty;

                var agent = _info.GetAgentByCodeIn(pAgentCodeIn).FirstOrDefault();
                _agentDisplay = (agent != null) ? String.Format("{0} {1}", agent.wAgentCode_Display, agent.wCName) : string.Empty;

                _summary = _info.GetRptCreditControl_Summary(pAgentCodeIn).FirstOrDefault();

                ExcelWorksheet _sheet = __excel.Worksheets[0];
                InitWorkSheet(_sheet);

                int _rowNum = 20;

                #region 信貸額
                _sheet.Cells["A" + _rowNum].Value = langDict["txtCreditAmt"];
                _sheet.Cells["A" + _rowNum].Style.Font.Weight = ExcelFont.BoldWeight;
                _rowNum++;
                _sheet.Cells["A" + _rowNum].Value = langDict["txtShareCredit10k"];
                _sheet.Cells["B" + _rowNum].Value = langDict["wMthInterestAmt10k"];
                _sheet.Cells["C" + _rowNum].Value = langDict["txtMarkerAmount10K"];
                _sheet.Cells["D" + _rowNum].Value = langDict["txtUMarkerAmount10K"];
                _sheet.Cells["E" + _rowNum].Value = langDict["wFreezeAmt"];
                _rowNum++;

                var s1 = _info.GetCreditControlAgentList(pAgentCodeIn);
                foreach (var item in s1) {
                    _sheet.Cells["A" + _rowNum].Value = item.wCapitalAmt / Utils.AmtBase();
                    _sheet.Cells["A" + _rowNum].Style.HorizontalAlignment = HorizontalAlignmentStyle.Left;
                    _sheet.Cells["B" + _rowNum].Value = item.wMthInterestAmt / Utils.AmtBase();
                    _sheet.Cells["B" + _rowNum].Style.HorizontalAlignment = HorizontalAlignmentStyle.Left;
                    _sheet.Cells["C" + _rowNum].Value = item.wCreditAmt / Utils.AmtBase();
                    _sheet.Cells["C" + _rowNum].Style.HorizontalAlignment = HorizontalAlignmentStyle.Left;
                    _sheet.Cells["D" + _rowNum].Value = (item.wCreditCapitalAmt / Utils.AmtBase() < 0) ? string.Concat("(", (String.Format("{0:#,##0.####;(#,##0.####)}", item.wCreditCapitalAmt / Utils.AmtBase())).ToString().Substring(1)) : (item.wCreditCapitalAmt / Utils.AmtBase()).ToString();
                    _sheet.Cells["D" + _rowNum].Style.HorizontalAlignment = HorizontalAlignmentStyle.Left;
                    _sheet.Cells["E" + _rowNum].Value = String.Format("{0:#,##0.####;(#,##0.####)}", (item.wHoldChipAmtHKD ?? 0) / Utils.AmtBase());
                    _sheet.Cells["E" + _rowNum].Style.HorizontalAlignment = HorizontalAlignmentStyle.Left;

                    item.wCapitalAmt /= Utils.AmtBase();
                    item.wMthInterestAmt /= Utils.AmtBase();
                    item.wCreditCapitalAmt /= Utils.AmtBase();
                    item.wHoldChipAmtHKD /= Utils.AmtBase();
                    _rowNum++;
                }
                #endregion

                #region 聯絡人
                _rowNum++;
                var s2 = _info.GetCreditControlAgentContactPerson(pAgentCodeIn);

                _sheet.Cells["A" + _rowNum].Value = langDict["txtContactPerson"];
                _sheet.Cells["A" + _rowNum].Style.Font.Weight = ExcelFont.BoldWeight;
                _rowNum++;
                _sheet.Cells["A" + _rowNum].Value = langDict["global_txtCName"];
                _sheet.Cells["B" + _rowNum].Value = langDict["wIdentity"];
                _sheet.Cells["C" + _rowNum].Value = langDict["global_txtLanguage"];
                _sheet.Cells["D" + _rowNum].Value = langDict["global_txtTel"];
                _rowNum++;
                foreach (var item in s2) {
                    _sheet.Cells["A" + _rowNum].Value = item.wCName;
                    _sheet.Cells["B" + _rowNum].Value = RollsMary.Share.Global.OptionLst.AuthIdentityLst.Options.Where(x => x.Key == item.wAuthIdentity).Select(x => x.Title).FirstOrDefault();
                    _sheet.Cells["C" + _rowNum].Value = item.wLang1;
                    _sheet.Cells["D" + _rowNum].Value = item.wTel;
                    _rowNum++;
                }
                #endregion

                #region 貸款
                _rowNum++;
                var s3 = _info.GetCreditControlAgentIOUOutstanding(pAgentCodeIn);
                _sheet.Cells["A" + _rowNum].Value = langDict["txtGrpMarker"];
                _sheet.Cells["A" + _rowNum].Style.Font.Weight = ExcelFont.BoldWeight;
                _rowNum++;
                _sheet.Cells["A" + _rowNum].Value = langDict["global_txtBadDebt"];
                _sheet.Cells["B" + _rowNum].Value = langDict["wType"];
                _sheet.Cells["C" + _rowNum].Value = langDict["wTranType"];
                _sheet.Cells["D" + _rowNum].Value = langDict["wDate"];
                _sheet.Cells["E" + _rowNum].Value = langDict["wRefNo"];
                _sheet.Cells["F" + _rowNum].Value = langDict["global_txtAgent"];
                _sheet.Cells["G" + _rowNum].Value = langDict["global_txtBorrower"];
                _sheet.Cells["H" + _rowNum].Value = langDict["global_txtCurrCode"];
                _sheet.Cells["I" + _rowNum].Value = langDict["txtAmount10k"];
                _sheet.Cells["J" + _rowNum].Value = langDict["txtPenalty"];
                _sheet.Cells["K" + _rowNum].Value = langDict["wPendingAmount"];
                _sheet.Cells["L" + _rowNum].Value = langDict["wDaysPassed"];
                _sheet.Cells["M" + _rowNum].Value = langDict["wLastSettleDate"];
                _rowNum++;
                foreach (var item in s3) {
                    _sheet.Cells["A" + _rowNum].Value = item.wBadDebt.Equals('N') ? string.Empty : item.wBadDebt.ToString();
                    _sheet.Cells["B" + _rowNum].Value = IOUTypeLst.Options.Where(x => x.Key.Equals(item.wMType)).FirstOrDefault().Title;
                    _sheet.Cells["C" + _rowNum].Value = IOUTranTypeLst.Options_All.Where(x => x.Key.Equals(item.wTranType)).FirstOrDefault().Title;
                    _sheet.Cells["D" + _rowNum].Value = Convert.ToDateTime(item.wCurDateTime).ToString("yy-MM-dd HH:mm").Equals("01-01-01 00:00") ? string.Empty : Convert.ToDateTime(item.wCurDateTime).ToString("yy-MM-dd HH:mm");
                    _sheet.Cells["E" + _rowNum].Value = item.wRefNo;
                    _sheet.Cells["F" + _rowNum].Value = item.wAgentCode;
                    _sheet.Cells["G" + _rowNum].Value = item.wCustCName;
                    _sheet.Cells["H" + _rowNum].Value = StaticSysInfo.mCurrency.Where(x => x.wCurrCode == item.wCurrCode).Select(x => x.wCName).FirstOrDefault();
                    _sheet.Cells["I" + _rowNum].Value = String.Format("{0:#,##0.####;(#,##0.####)}", item.wAmount / Utils.AmtBase());
                    _sheet.Cells["J" + _rowNum].Value = String.Format("{0:#,##0.####;(#,##0.####)}", item.wPenalty / Utils.AmtBase());
                    _sheet.Cells["K" + _rowNum].Value = String.Format("{0:#,##0.####;(#,##0.####)}", item.wOutstanding / Utils.AmtBase());
                    _sheet.Cells["L" + _rowNum].Value = item.wDayPassed;
                    _sheet.Cells["M" + _rowNum].Value = Convert.ToDateTime(item.wLastSettleDate).ToString(ConstantString.STR_DATE).Equals("2001-01-01") ? string.Empty : Convert.ToDateTime(item.wLastSettleDate).ToString(ConstantString.STR_DATE);
                    _rowNum++;
                }
                #endregion

                #region 還款記錄
                _rowNum++;
                var s4 = _info.GetCreditControlAgentIOUReturn(pAgentCodeIn);
                _sheet.Cells["A" + _rowNum].Value = langDict["txtReturnRecords"];
                _sheet.Cells["A" + _rowNum].Style.Font.Weight = ExcelFont.BoldWeight;
                _rowNum++;
                _sheet.Cells["A" + _rowNum].Value = langDict["wType"];
                _sheet.Cells["B" + _rowNum].Value = langDict["wTranType"];
                _sheet.Cells["C" + _rowNum].Value = langDict["wDate"];
                _sheet.Cells["D" + _rowNum].Value = langDict["wRefNo"];
                _sheet.Cells["E" + _rowNum].Value = langDict["global_txtCurrCode"];
                _sheet.Cells["F" + _rowNum].Value = langDict["txtAmount10k"];
                _sheet.Cells["G" + _rowNum].Value = langDict["txtIOUReturn_10K"];
                _sheet.Cells["H" + _rowNum].Value = langDict["txtReturnInterest10k"];
                _sheet.Cells["I" + _rowNum].Value = langDict["wPendingAmount"];
                _sheet.Cells["J" + _rowNum].Value = langDict["wReturnType"];
                _rowNum++;
                foreach (var item in s4) {
                    _sheet.Cells["A" + _rowNum].Value = IOUTypeLst.Options.Where(x => x.Key.Equals(item.wMType)).FirstOrDefault().Title;
                    _sheet.Cells["B" + _rowNum].Value = IOUTranTypeLst.Options_All.Where(x => x.Key.Equals(item.wTranType)).FirstOrDefault().Title;
                    _sheet.Cells["C" + _rowNum].Value = Convert.ToDateTime(item.wCurDateTime).ToString("yy-MM-dd HH:mm").Equals("01-01-01 00:00") ? string.Empty : Convert.ToDateTime(item.wCurDateTime).ToString("yy-MM-dd HH:mm");
                    _sheet.Cells["D" + _rowNum].Value = item.wRefNo;
                    _sheet.Cells["E" + _rowNum].Value = StaticSysInfo.mCurrency.Where(x => x.wCurrCode == item.wCurrCode).Select(x => x.wCName).FirstOrDefault();
                    _sheet.Cells["F" + _rowNum].Value = String.Format("{0:#,##0.####;(#,##0.####)}", item.wAmount/Utils.AmtBase());
                    _sheet.Cells["G" + _rowNum].Value = String.Format("{0:#,##0.####;(#,##0.####)}", item.wRtnAmount/Utils.AmtBase());
                    _sheet.Cells["H" + _rowNum].Value = String.Format("{0:#,##0.####;(#,##0.####)}", item.wPenaltyRtnAmount/Utils.AmtBase());
                    _sheet.Cells["I" + _rowNum].Value = String.Format("{0:#,##0.####;(#,##0.####)}", item.wOutStanding/Utils.AmtBase());
                    _sheet.Cells["J" + _rowNum].Value = IOUReturnTypeOptLst.Options.Where(x => x.Key.Equals(item.wReturnType)).FirstOrDefault().Title;
                    _rowNum++;
                }
                #endregion

                #region 聯絡記錄
                _rowNum++;
                var s5 = _info.GetCreditControlAgentContactHistory(pAgentCodeIn);
                _sheet.Cells["A" + _rowNum].Value = langDict["txtContactRecord"];
                _sheet.Cells["A" + _rowNum].Style.Font.Weight = ExcelFont.BoldWeight;
                _rowNum++;
                _sheet.Cells["A" + _rowNum].Value = langDict["wContactDate"];
                _sheet.Cells["B" + _rowNum].Value = langDict["wContactPerson"];
                _sheet.Cells["C" + _rowNum].Value = langDict["wContactMethod"];
                _sheet.Cells["D" + _rowNum].Value = langDict["wResponse"];
                _sheet.Cells["E" + _rowNum].Value = langDict["wSolution"];
                _sheet.Cells["F" + _rowNum].Value = langDict["global_txtRemark"];
                _sheet.Cells["G" + _rowNum].Value = langDict["txtSolutionExpDate"];
                _sheet.Cells["H" + _rowNum].Value = langDict["wFollowDateTime"];
                _sheet.Cells["I" + _rowNum].Value = langDict["txtAppointmentDate"];
                _sheet.Cells["J" + _rowNum].Value = langDict["wLabel"];
                _rowNum++;
                foreach (var item in s5) {
                    _sheet.Cells["A" + _rowNum].Value = Convert.ToDateTime(item.wContactDate).ToString(ConstantString.STR_DATE).Equals("2001-01-01") ? string.Empty : Convert.ToDateTime(item.wContactDate).ToString(ConstantString.STR_DATE);
                    _sheet.Cells["B" + _rowNum].Value = item.wContactCName;
                    _sheet.Cells["C" + _rowNum].Value = RollsMary.Share.Global.OptionLst.CreidtControlContactsV2TypeLst.Options.Where(x => x.Key == item.wType).Select(x => x.Title).FirstOrDefault();
                    _sheet.Cells["D" + _rowNum].Value = item.wResponse;
                    _sheet.Cells["E" + _rowNum].Value = item.wSolution;
                    _sheet.Cells["F" + _rowNum].Value = item.wRemark;
                    _sheet.Cells["G" + _rowNum].Value = Convert.ToDateTime(item.wSolutionExpDate).ToString(ConstantString.STR_DATE).Equals("2001-01-01") ? string.Empty : Convert.ToDateTime(item.wSolutionExpDate).ToString(ConstantString.STR_DATE);
                    _sheet.Cells["H" + _rowNum].Value = Convert.ToDateTime(item.wFollowDateTime).ToString(ConstantString.STR_DATE).Equals("2001-01-01") ? string.Empty : Convert.ToDateTime(item.wFollowDateTime).ToString(ConstantString.STR_DATE);
                    _sheet.Cells["I" + _rowNum].Value = Convert.ToDateTime(item.wAppointmentDate).ToString(ConstantString.STR_DATEMINUTE).Equals("2001-01-01 00:00") ? string.Empty : Convert.ToDateTime(item.wAppointmentDate).ToString(ConstantString.STR_DATEMINUTE);
                    _sheet.Cells["J" + _rowNum].Value = string.Empty;// item.wLabel;
                    _rowNum++;
                }
                #endregion

                #region 資產
                _rowNum++;
                var s6 = _info.GetCreditControlAgentDocument(pAgentCodeIn);
                _sheet.Cells["A" + _rowNum].Value = langDict["txtAssetsRecord"];
                _sheet.Cells["A" + _rowNum].Style.Font.Weight = ExcelFont.BoldWeight;
                _rowNum++;
                _sheet.Cells["A" + _rowNum].Value = langDict["wDate"];
                _sheet.Cells["B" + _rowNum].Value = langDict["wType"];
                _sheet.Cells["C" + _rowNum].Value = langDict["global_txtRemark"];
                _sheet.Cells["D" + _rowNum].Value = langDict["wAttachFile"];
                _rowNum++;
                foreach (var item in s6) {
                    _sheet.Cells["A" + _rowNum].Value = Convert.ToDateTime(item.wUpdDt).ToString(ConstantString.STR_DATE).Equals("2001-01-01")?string.Empty : Convert.ToDateTime(item.wUpdDt).ToString(ConstantString.STR_DATE);
                    _sheet.Cells["B" + _rowNum].Value = item.wType;
                    _sheet.Cells["C" + _rowNum].Value = item.wDesc;
                    _sheet.Cells["D" + _rowNum].Value = item.wDocName;
                    _rowNum++;

                }
                #endregion

            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            if (pKioskType.Equals("Y"))
                return ExportPDF(__excel);
            else
                return ExportExcelStream(__excel);
        }

        public void InitWorkSheet(ExcelWorksheet _sheet) {

            _sheet.Cells["A1"].Value = langDict["txtTitle"]; //Title
            _sheet.Cells["A2"].Value = _agentTree;
            _sheet.Cells["A3"].Value = langDict["global_txtAgent"] + ":";
            _sheet.Cells["B3"].Value = _agentDisplay;
            _sheet.Cells["K2"].Value = langDict["txtPrintDate"] + ":";
            _sheet.Cells["K3"].Value = langDict["txtRptPrintLocation"] + ":";

            _sheet.Cells["L2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE); //PrintDate
            _sheet.Cells["L3"].Value = __compMainName;

            _sheet.Cells["C6"].Value = langDict["txtMarkerAmount10K"] + ":";
            _sheet.Cells["C7"].Value = langDict["txtAmountOverdue10k"] + ":";
            _sheet.Cells["C8"].Value = langDict["txtAmountAlmostOverdue10k"] + ":";
            _sheet.Cells["C9"].Value = langDict["txtDownLineAmount10k"] + ":";
            _sheet.Cells["C10"].Value = langDict["txtDownLineOverDue10k"] + ":";
            _sheet.Cells["C11"].Value = langDict["txtDownLineAlmostOverDue10k"] + ":";
            _sheet.Cells["C12"].Value = langDict["txtLongestOverdueDays"] + ":";
            _sheet.Cells["C13"].Value = langDict["txtNumOfMarker"] + ":";
            _sheet.Cells["C14"].Value = langDict["txtNumOfOverdue"] + ":";
            _sheet.Cells["C15"].Value = langDict["txtDailyPenaltyAdd10k"] + ":";
            _sheet.Cells["C16"].Value = langDict["txtDownlineDailyPenaltyAdd10k"] + ":";
            _sheet.Cells["C17"].Value = langDict["txtPenaltyInterest"] + ":";
            _sheet.Cells["C18"].Value = langDict["txtDownlinePenaltyInterest10k"] + ":";

            _sheet.Cells["D6"].Value = String.Format("{0:#,##0.####;(#,##0.####)}", (_summary.wAmountHKD ?? 0) / Utils.AmtBase());
            _sheet.Cells["D7"].Value = String.Format("{0:#,##0.####;(#,##0.####)}", (_summary.wOverdueHKD ?? 0) / Utils.AmtBase());
            _sheet.Cells["D8"].Value = String.Format("{0:#,##0.####;(#,##0.####)}", (_summary.wAlmostDueHKD ?? 0) / Utils.AmtBase());
            _sheet.Cells["D9"].Value = String.Format("{0:#,##0.####;(#,##0.####)}", (_summary.wAmountHKD_Sub ?? 0) / Utils.AmtBase());
            _sheet.Cells["D10"].Value = String.Format("{0:#,##0.####;(#,##0.####)}", (_summary.wOverdueHKD_Sub ?? 0) / Utils.AmtBase());
            _sheet.Cells["D11"].Value = String.Format("{0:#,##0.####;(#,##0.####)}", (_summary.wAlmostDueHKD_Sub ?? 0) / Utils.AmtBase());
            _sheet.Cells["D12"].Value = String.Format("{0:#,##0;(#,##0)}", _summary.wDayPassed);
            _sheet.Cells["D13"].Value = String.Format("{0:#,##0;(#,##0)}", _summary.wIOUCount);
            _sheet.Cells["D14"].Value = String.Format("{0:#,##0;(#,##0)}", _summary.wOverdueCount);
            _sheet.Cells["D15"].Value = String.Format("{0:#,##0.####;(#,##0.####)}", (_summary.wDailyPenalty ?? 0) / Utils.AmtBase());
            _sheet.Cells["D16"].Value = String.Format("{0:#,##0.####;(#,##0.####)}", (_summary.wDailyPenalty_Sub ?? 0) / Utils.AmtBase());
            _sheet.Cells["D17"].Value = String.Format("{0:#,##0.####;(#,##0.####)}", (_summary.wIOUPenaltyHKD ?? 0) / Utils.AmtBase());
            _sheet.Cells["D18"].Value = String.Format("{0:#,##0.####;(#,##0.####)}", (_summary.wIOUPenaltyHKD_Sub ?? 0) / Utils.AmtBase());

            _sheet.Cells["G6"].Value = langDict["txtFreezeAmount10k"];
            _sheet.Cells["G7"].Value = langDict["global_txtChipTranTypeB_10K"];
            _sheet.Cells["G8"].Value = langDict["wIAmount_10k"];
            _sheet.Cells["G9"].Value = langDict["txtMthInterestBill10k"];
            _sheet.Cells["G10"].Value = langDict["txtOutstandingCommission"] + langDict["global_txt10k"];
            _sheet.Cells["G11"].Value = langDict["txtShowShareCredit"];
            _sheet.Cells["G12"].Value = langDict["wCreditAmt"];
            _sheet.Cells["G13"].Value = langDict["txtUMarkerAmount10K"];
            _sheet.Cells["G14"].Value = langDict["txtMasterCasinoCreditAmt"];
            _sheet.Cells["G15"].Value = langDict["txtRemainCreditDay"];
            _sheet.Cells["G16"].Value = langDict["txtOverdueOrderpercent"];
            _sheet.Cells["G17"].Value = langDict["txtOverdueAmtpercent"];


            _sheet.Cells["H6"].Value = String.Format("{0:#,##0.####;(#,##0.####)}", (_summary.wHoldChipAmtHKD ?? 0) / Utils.AmtBase());
            _sheet.Cells["H7"].Value = String.Format("{0:#,##0.####;(#,##0.####)}", (_summary.wStoreCashChipHKD ?? 0) / Utils.AmtBase());
            _sheet.Cells["H8"].Value = String.Format("{0:#,##0.####;(#,##0.####)}", (_summary.wStoreChipHKD ?? 0) / Utils.AmtBase());
            _sheet.Cells["H9"].Value = String.Format("{0:#,##0.####;(#,##0.####)}", (_summary.wMthInterestAmtHKD ?? 0) / Utils.AmtBase());
            _sheet.Cells["H10"].Value = String.Format("{0:#,##0.####;(#,##0.####)}", (_summary.wOutStandingCommAmt ?? 0) / Utils.AmtBase());
            _sheet.Cells["H11"].Value = String.Format("{0:#,##0.####;(#,##0.####)}", (_summary.wCapitalAmt ?? 0) / Utils.AmtBase());
            _sheet.Cells["H12"].Value = String.Format("{0:#,##0.####;(#,##0.####)}", (_summary.wCreditAmt ?? 0) / Utils.AmtBase());
            _sheet.Cells["H13"].Value = String.Format("{0:#,##0.####;(#,##0.####)}", (_summary.wCreditCapitalAmt ?? 0) / Utils.AmtBase());
            _sheet.Cells["H14"].Value = String.Format("{0:#,##0.####;(#,##0.####)}", (_summary.wMasterCasinoCreditAmt ?? 0) / Utils.AmtBase());
            _sheet.Cells["H15"].Value = String.Format("{0:#,##0;(#,##0)}", _summary.wCreditExpDay ?? 0);
            _sheet.Cells["H16"].Value = String.Format("{0:#,##0.00;(#,##0.00)}%", _summary.wOverdueAmtPc);
            _sheet.Cells["H17"].Value = String.Format("{0:#,##0.00;(#,##0.00)}%", _summary.wOverdueOrderPc);

        }
    }
}