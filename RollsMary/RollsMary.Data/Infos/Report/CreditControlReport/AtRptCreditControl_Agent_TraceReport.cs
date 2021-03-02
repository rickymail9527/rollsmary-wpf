using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using RollsMary.Data.ReportTemplate.ActiveReport;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 信貸監控個人報表
    /// AtRptCreditControl_Agent_TraceReport
    /// </summary>
    public class AtRptCreditControl_Agent_TraceReport : BaseActiveReport, IActiveReport {

        public AtRptCreditControl_Agent_TraceReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            var subRptList = new List<DataDynamics.ActiveReports.ActiveReport>(6); 
            subRptList.Add(new AtRptCreditControl_Sub_AgentData());
            subRptList.Add(new AtRptCreditControl_Sub_ContactPersonData());
            subRptList.Add(new AtRptCreditControl_Sub_IOUOutstandingData());
            subRptList.Add(new AtRptCreditControl_Sub_AgentIOUReturnData());
            subRptList.Add(new AtRptCreditControl_Sub_ContactHistoryData());
            subRptList.Add(new AtRptCreditControl_Sub_DocumentData());

            
            var _info = new ReportInfo();
            
            
            var s1 = _info.GetCreditControlAgentList(pAgentCodeIn);
            var s2 = _info.GetCreditControlAgentContactPerson(pAgentCodeIn);
            var s3 = _info.GetCreditControlAgentIOUOutstanding(pAgentCodeIn);
            var s4 = _info.GetCreditControlAgentIOUReturn(pAgentCodeIn);
            var s5 = _info.GetCreditControlAgentContactHistory(pAgentCodeIn);
            var s6 = _info.GetCreditControlAgentDocument(pAgentCodeIn);
            foreach (var item in s1) {
                item.wCreditAmt /= Utils.AmtBase();
                item.wCapitalAmt /= Utils.AmtBase();
                item.wMthInterestAmt /= Utils.AmtBase();
                item.wCreditCapitalAmt /= Utils.AmtBase();
                item.wHoldChipAmtHKD /= Utils.AmtBase();
            }
            foreach (var item in s2) {
                item.wAuthIdentity = RollsMary.Share.Global.OptionLst.AuthIdentityLst.Options.Where(x => x.Key == item.wAuthIdentity).Select(x => x.Title).FirstOrDefault();
            }
            foreach (var item in s3) {
                item.wBadDebt = item.wBadDebt == 'Y' ? 'V' : ' ';
                item.wMType = RollsMary.Share.Global.OptionLst.IOUTypeLst.Options.Where(x => x.Key == item.wMType).Select(x => x.Title).FirstOrDefault();
                item.wTranType = RollsMary.Share.Global.OptionLst.IOUTranTypeLst.Options_All.Where(x => x.Key == item.wTranType).Select(x => x.Title).FirstOrDefault();
                item.wCurrCode = StaticSysInfo.mCurrency.Where(x => x.wCurrCode == item.wCurrCode).Select(x => x.wCName).FirstOrDefault();
                item.wAmount /= Utils.AmtBase();
                item.wPenalty /= Utils.AmtBase();
                item.wOutstanding /= Utils.AmtBase();
            }
            foreach (var item in s4) {
                item.wMType = RollsMary.Share.Global.OptionLst.IOUTypeLst.Options.Where(x => x.Key == item.wMType).Select(x => x.Title).FirstOrDefault();
                item.wTranType = RollsMary.Share.Global.OptionLst.IOUTranTypeLst.Options_All.Where(x => x.Key == item.wTranType).Select(x => x.Title).FirstOrDefault();
                item.wCurrCode = StaticSysInfo.mCurrency.Where(x => x.wCurrCode == item.wCurrCode).Select(x => x.wCName).FirstOrDefault();
                item.wAmount /= Utils.AmtBase();
                item.wRtnAmount /= Utils.AmtBase();
                item.wPenaltyRtnAmount /= Utils.AmtBase();
                item.wOutStanding /= Utils.AmtBase();
                item.wReturnType = RollsMary.Share.Global.OptionLst.IOUReturnTypeOptLst.Options.Where(x => x.Key == item.wReturnType).Select(x => x.Title).FirstOrDefault();
            }
            foreach (var item in s5) {
                item.wType = RollsMary.Share.Global.OptionLst.CreidtControlContactsV2TypeLst.Options.Where(x => x.Key == item.wType).Select(x => x.Title).FirstOrDefault();
            }
            var sources = new List<object>() { s1,s2,s3,s4,s5,s6 };
           
            AtRptCreditControl_Agent_Trace rpt_cb = new AtRptCreditControl_Agent_Trace(subRptList, sources);
            rpt_cb.DataSource = sources;

            var agent = _info.GetAgentByCodeIn(pAgentCodeIn).FirstOrDefault();
            if (agent != null) {
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgent", Value = String.Format("{0} {1}", agent.wAgentCode_Display, agent.wCName), PromptUser = false });
            }
            var summary = _info.GetRptCreditControl_Summary(pAgentCodeIn).FirstOrDefault();
            if (summary != null) {
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wAmountHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wAmountHKD ?? 0) / Utils.AmtBase()), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wOverdueHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wOverdueHKD ?? 0) / Utils.AmtBase()), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wAlmostDueHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wAlmostDueHKD ?? 0) / Utils.AmtBase()), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wAmountHKD_Sub", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wAmountHKD_Sub ?? 0) / Utils.AmtBase()), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wOverdueHKD_Sub", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wOverdueHKD_Sub ?? 0) / Utils.AmtBase()), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wAlmostDueHKD_Sub", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wAlmostDueHKD_Sub ?? 0) / Utils.AmtBase()), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wDayPassed", Value = String.Format("{0:#,##0;(#,##0)}", summary.wDayPassed), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wIOUCount", Value = String.Format("{0:#,##0;(#,##0)}", summary.wIOUCount), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wOverdueCount", Value = String.Format("{0:#,##0;(#,##0)}", summary.wOverdueCount), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wDailyPenalty", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wDailyPenalty ?? 0) / Utils.AmtBase()), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wDailyPenalty_Sub", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wDailyPenalty_Sub ?? 0) / Utils.AmtBase()), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wIOUPenaltyHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wIOUPenaltyHKD ?? 0) / Utils.AmtBase()), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wIOUPenaltyHKD_Sub", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wIOUPenaltyHKD_Sub ?? 0) / Utils.AmtBase()), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wHoldChipAmtHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wHoldChipAmtHKD ?? 0) / Utils.AmtBase()), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wStoreCashChipHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wStoreCashChipHKD ?? 0) / Utils.AmtBase()), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wStoreChipHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wStoreChipHKD ?? 0) / Utils.AmtBase()), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wMthInterestAmtHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wMthInterestAmtHKD ?? 0) / Utils.AmtBase()), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wOutStandingCommAmt", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wOutStandingCommAmt ?? 0) / Utils.AmtBase()), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wCapitalAmt", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wCapitalAmt ?? 0) / Utils.AmtBase()), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wCreditAmt", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wCreditAmt ?? 0) / Utils.AmtBase()), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wCreditCapitalAmt", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wCreditCapitalAmt ?? 0) / Utils.AmtBase()), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wMasterCasinoCreditAmt", Value = String.Format("{0:#,##0.####;(#,##0.####)}", (summary.wMasterCasinoCreditAmt ?? 0) / Utils.AmtBase()), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wCreditExpDay", Value = String.Format("{0:#,##0;(#,##0)}", summary.wCreditExpDay ?? 0), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wOverdueAmtPc", Value = String.Format("{0:#,##0.00;(#,##0.00)}%", summary.wOverdueAmtPc), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wOverdueOrderPc", Value = String.Format("{0:#,##0.00;(#,##0.00)}%", summary.wOverdueOrderPc), PromptUser = false });
            }
            else {
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wAmountHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wOverdueHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wAlmostDueHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wAmountHKD_Sub", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wOverdueHKD_Sub", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wAlmostDueHKD_Sub", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wDayPassed", Value = String.Format("{0:#,##0;(#,##0)}", 0), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wIOUCount", Value = String.Format("{0:#,##0;(#,##0)}", 0), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wOverdueCount", Value = String.Format("{0:#,##0;(#,##0)}", 0), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wDailyPenalty", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wDailyPenalty_Sub", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wIOUPenaltyHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wIOUPenaltyHKD_Sub", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wHoldChipAmtHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wStoreCashChipHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wStoreChipHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wMthInterestAmtHKD", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wOutStandingCommAmt", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wCapitalAmt", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wCreditAmt", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wCreditCapitalAmt", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wMasterCasinoCreditAmt", Value = String.Format("{0:#,##0.####;(#,##0.####)}", 0), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wCreditExpDay", Value = String.Format("{0:#,##0;(#,##0)}", 0), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wOverdueAmtPc", Value = String.Format("{0:#,##0.00;(#,##0.00)}%", 0), PromptUser = false });
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wOverdueOrderPc", Value = String.Format("{0:#,##0.00;(#,##0.00)}%", 0), PromptUser = false });
            }

            var tree = _info.GetAgentTree(pAgentCodeIn).ToList();
            if (tree != null && tree.Count > 0) {
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wAgentTree", Value = String.Join(" > ", tree.Select(x => x.wAgentCode_Old)), PromptUser = false });
            }
            else {
                rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "wAgentTree", Value = "", PromptUser = false });
            }


            //rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pDate", Value = pDate.ToString(ConstantString.STR_DATE), PromptUser = false });
            
            //rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLineGrp", Value = pLineGrp, PromptUser = false });
            //rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pShift", Value = pShift, PromptUser = false });
            //rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });
            rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
            rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });

            rpt_cb.Run(false);

            return ExportPDF(rpt_cb.Document);
            //}
            //else
            //{
            //    PrintNotRecord();
            //}
        }
    }
}