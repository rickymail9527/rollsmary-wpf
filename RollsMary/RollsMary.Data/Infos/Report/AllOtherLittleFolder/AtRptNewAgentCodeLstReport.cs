using System;
using System.Collections.Specialized;
using System.Linq;
using RollsMary.Data.ReportTemplate.ActiveReport;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// ExportRptNewAgentCodeLst
    /// </summary>
    public class AtRptNewAgentCodeLstReport : BaseActiveReport, IActiveReport {

        public AtRptNewAgentCodeLstReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            if (__valCollect["pAgentCode"] is string) pAgentCode = __valCollect["pAgentCode"].ToString();
            if (__valCollect["pFromNum"] is string) int.TryParse(__valCollect["pFromNum"].ToString(), out pFromNum);
            if (__valCollect["pToNum"] is string) int.TryParse(__valCollect["pToNum"].ToString(), out pToNum);
            RptNewCodeLst report = new RptNewCodeLst();
            var _info = new ReportInfo();
            //Generate TextBox and Added To Report
            try {
                if (pFromNum < 1 || pFromNum > 999999)
                    pFromNum = 1;
                if (pToNum < 1 || pToNum > 999999)
                    pToNum = 1;

                report.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = pAgentCode, PromptUser = false });
                report.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });
                report.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
                report.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });

                var _lst = _info.GetNewAgentCode(pAgentCode, pFromNum, pToNum).AsEnumerable();
                //Parse Data into a Data Strcuture

                report.DataSource = _lst;
                report.Run(false);
                return ExportPDF(report.Document);
            }
            catch (Exception ex) {
                //Response.Write(ex.Message);
                AcsUtils.ActiveReportLogAndThrowException(ex.Message, ex);
                return EmptyPDFDocument;
            }
        }
    }
}