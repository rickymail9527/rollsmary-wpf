
using GemBox.Spreadsheet;
using System;
using System.Collections.Specialized;

namespace RollsMary.Data.Infos.Report.OtherReport {
    public class ExMDAgentFollowMovementDtlTemplate : BaseExcelReport, IExcelReport {
        public ExMDAgentFollowMovementDtlTemplate(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }
        public byte[] ExportExcelReport() {
            string pReport = "";

            if (__valCollect["pReport"] is string) pReport = __valCollect["pReport"].ToString();
            string _reportName = "";
            switch (pReport) {
                case "ExMDAGENTFOLLOWMOVEMENTDTL_Template":
                    _reportName = "ExcelTemplate\\ExRptMDAGENTFOLLOWMOVEMENTDTL_Template.xlsx";
                    break;
                case "ExVIPAGENTFOLLOWMOVEMENTDTL_Template":
                    _reportName = "ExcelTemplate\\ExRptVIPAGENTFOLLOWMOVEMENTDTL_Template.xlsx";
                    break;
                case "ExMEMAGENTFOLLOWMOVEMENTDTL_Template":
                    _reportName = "ExcelTemplate\\ExRptMEMAGENTFOLLOWMOVEMENTDTL_Template.xlsx";
                    break;
                default:
                    break;
            }
            //string _reportName = pReport == "ExVIPAGENTFOLLOWMOVEMENTDTL_Template" ? "ExcelTemplate\\ExRptVIPAGENTFOLLOWMOVEMENTDTL_Template.xlsx" : "ExcelTemplate\\ExRptMDAGENTFOLLOWMOVEMENTDTL_Template.xlsx";

            string _templatePath = __currDirectory + _reportName;
            ReportInfo _info = new ReportInfo();
            try {


                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);// SysUtil.WriteEvtLog("error", "ExcelExport-ExportAtRptChipTran excel", ex);
            }
            return __streamArr;

        }
    }
}
