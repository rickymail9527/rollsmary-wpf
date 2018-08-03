using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.ReportTemplate.ActiveReport;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// ExportAtRptCounterBalSettle
    /// </summary>
    public class AtRptCounterBalSettleReport : BaseActiveReport, IActiveReport {

        public AtRptCounterBalSettleReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            if (__valCollect["pCompanies"] is string) pCompanies = __valCollect["pCompanies"].ToString();
            if (__valCollect["pCages"] is string) pCages = __valCollect["pCages"].ToString();
            if (__valCollect["pDate"] is string) DateTime.TryParse(__valCollect["pDate"].ToString(), out pDate);
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pIsAllLine"] is string) pIsAllLine = __valCollect["pIsAllLine"].ToString();
            if (__valCollect["pIsViewAll"] is string) pIsViewAll = __valCollect["pIsViewAll"].ToString();
            var _info = new ReportInfo();
            //pCompaniesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompanies, StatusType.ALL);
            pCompaniesStr = _info.GetRptFnCagesStr(String.Empty, String.Empty, pCages, StatusType.ALL);

            AtRptCounterBalSettle rptCounterBalSettle = new AtRptCounterBalSettle();
            List<GetRptCounterBalResult> _rptCounterBalSettle = _info.GetRptCounterBal(pCompanies, pCages, pDate, pLineGrp, pIsAllLine, pIsViewAll).ToList();
            List<GetRptCounterBalRollInfoResult> _rptCounterBalSettleRollInfo = _info.GetRptCounterBalRollInfo(pCompanies, pCages, pDate, pLineGrp, pIsAllLine, pIsViewAll).ToList();

            if (_rptCounterBalSettleRollInfo.Count() > 0 || _rptCounterBalSettle.Count() > 0) {
                rptCounterBalSettle.SetParam(_rptCounterBalSettle);

                rptCounterBalSettle.DataSource = _rptCounterBalSettleRollInfo;

                rptCounterBalSettle.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pDate", Value = pDate.ToString(ConstantString.STR_DATE), PromptUser = false });
                rptCounterBalSettle.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompanies", Value = pCompaniesStr, PromptUser = false });
                rptCounterBalSettle.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLineGrp", Value = pLineGrp, PromptUser = false });
                rptCounterBalSettle.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });
                rptCounterBalSettle.Run(false);

                return ExportPDF(rptCounterBalSettle.Document);
                //rpt_cb.DataSource = _RollDataLst;
            } else {
                PrintNotRecord();
            }
            return EmptyPDFDocument;
        }
    }
}