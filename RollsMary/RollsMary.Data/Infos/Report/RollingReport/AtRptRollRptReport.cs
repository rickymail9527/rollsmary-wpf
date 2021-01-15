using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using RollsMary.Share;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.ReportTemplate.ActiveReport;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 查詢-->轉碼查詢-->tab轉碼日/月/年數表
    /// </summary>
    public class AtRptRollRptReport : BaseActiveReport, IActiveReport {

        public AtRptRollRptReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pCompanies"] is string) pCompanies = __valCollect["pCompanies"].ToString();
            if (__valCollect["pFAgentCode"] is string) pFAgentCode = __valCollect["pFAgentCode"].ToString();
            if (__valCollect["pTAgentCode"] is string) pTAgentCode = __valCollect["pTAgentCode"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());// DateTime.TryParse(__valCollect["pFDate"].ToString(), out pFDate);
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString()); //DateTime.TryParse(__valCollect["pTDate"].ToString(), out pTDate);
            if (__valCollect["pYrMth"] is string) pYrMth = __valCollect["pYrMth"].ToString();
            if (__valCollect["pYear"] is string) pYear = __valCollect["pYear"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pGrpCardMode"] is string) pGrpCardMode = __valCollect["pGrpCardMode"].ToString();
            if (__valCollect["pIsAllLine"] is string) pIsAllLine = __valCollect["pIsAllLine"].ToString();
            if (__valCollect["pIsViewAll"] is string) pIsViewAll = __valCollect["pIsViewAll"].ToString();
            var _info = new ReportInfo();
            //pCompaniesStr = GetCompanyName(pCompanies);
            pCompaniesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompanies, StatusType.ALL);

            if (pGrpCardMode == "F") {
                AtRptRolling rptRolling = new AtRptRolling();

                List<GetRptRollingResult> _rptRollinglist = _info.GetRptRolling(pType, pCompanies, pFAgentCode, pTAgentCode, (pFDate == null) ? DateTime.MinValue : (DateTime)pFDate, (pTDate == null) ? DateTime.MinValue : (DateTime)pTDate, pYrMth, pYear, pLineGrp, pGrpCardMode, pIsAllLine, pIsViewAll).OrderBy(c => c.rAgentCode).ToList();
                rptRolling.DataSource = _rptRollinglist;
                if (pType == "DAY") {
                    rptRolling.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pRptName", Value = Lang.txtRptRollingPenaltyDayLst, PromptUser = false });
                    rptRolling.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pSearchPeriod", Value = pFDate.ToString(), PromptUser = false });
                }
                else if (pType == "MTH") {
                    rptRolling.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pRptName", Value = Lang.txtRptRollingPenaltyMthLst, PromptUser = false });
                    rptRolling.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pSearchPeriod", Value = pYrMth, PromptUser = false });
                }
                else if (pType == "YER") {
                    rptRolling.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pRptName", Value = Lang.txtRptRollingPenaltyYrLst, PromptUser = false });
                    rptRolling.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pSearchPeriod", Value = pYear, PromptUser = false });
                }

                rptRolling.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompanies", Value = pCompaniesStr, PromptUser = false });
                rptRolling.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pDate", Value = DateTime.UtcNow.AddHours(8).Date.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });
                rptRolling.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLineGrp", Value = pLineGrp, PromptUser = false });
                rptRolling.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });
                rptRolling.Run(false);
                if (_rptRollinglist.Count > 0) {
                    ExportPDF(rptRolling.Document);
                }
                else {
                    PrintNotRecord();
                }
            }
            else {
                AtRptRolling3 rptRolling3 = new AtRptRolling3();

                List<GetRptRollingResult> _rptRollinglist3 = _info.GetRptRolling(pType, pCompanies, pFAgentCode, pTAgentCode, pFDate, pTDate, pYrMth, pYear, pLineGrp, pGrpCardMode, pIsAllLine, pIsViewAll).OrderBy(c => c.rAgentCode).ToList();
                rptRolling3.DataSource = _rptRollinglist3;
                if (pType == "DAY") {
                    rptRolling3.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pRptName", Value = Lang.txtRptRollingPenaltyDayLst, PromptUser = false });
                    rptRolling3.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pSearchPeriod", Value = pFDate.ToString(), PromptUser = false });
                }
                else if (pType == "MTH") {
                    rptRolling3.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pRptName", Value = Lang.txtRptRollingPenaltyMthLst, PromptUser = false });
                    rptRolling3.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pSearchPeriod", Value = pYrMth, PromptUser = false });
                }
                else if (pType == "YER") {
                    rptRolling3.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pRptName", Value = Lang.txtRptRollingPenaltyYrLst, PromptUser = false });
                    rptRolling3.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pSearchPeriod", Value = pYear, PromptUser = false });
                }

                rptRolling3.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompanies", Value = pCompaniesStr, PromptUser = false });
                rptRolling3.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pDate", Value = DateTime.UtcNow.AddHours(8).Date.ToString(), PromptUser = false });
                rptRolling3.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLineGrp", Value = pLineGrp, PromptUser = false });
                rptRolling3.Run(false);

                if (_rptRollinglist3.Count > 0) {
                    return ExportPDF(rptRolling3.Document);
                }
                else {
                    PrintNotRecord();
                }
            }
            return EmptyPDFDocument;
        }
    }
}