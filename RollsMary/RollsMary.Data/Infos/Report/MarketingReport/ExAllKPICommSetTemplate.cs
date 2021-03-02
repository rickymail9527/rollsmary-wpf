
using GemBox.Spreadsheet;
using System;
using System.Collections.Specialized;

namespace RollsMary.Data.Infos.Report.OtherReport {
    public class ExAllKPICommSetTemplate : BaseExcelReport, IExcelReport {
        public ExAllKPICommSetTemplate(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }
        public byte[] ExportExcelReport() {
            string pReport = "";
            string _reportName = "ExcelTemplate\\";

            if (__valCollect["pReport"] is string) pReport = __valCollect["pReport"];

            switch (pReport) {
                case "ExKPICommSet_Template":
                    _reportName += "ExKPICommSet_Template.xlsx";
                    break;
                case "ExKPIRoleCommSet_Template":
                    _reportName += "ExKPIRoleCommSet_Template.xlsx";
                    break;
                case "ExKPITeamTargetCommSet_Template":
                    _reportName += "KPITeamTargetSet_Template.xlsx";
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
