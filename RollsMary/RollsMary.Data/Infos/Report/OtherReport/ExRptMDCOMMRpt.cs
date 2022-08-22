using System;
using System.Collections.Specialized;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Data.Infos.Report.OtherReport {
    class ExRptMDCOMMRpt : BaseExcelReport, IExcelReport {

        public ExRptMDCOMMRpt(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            string LoginLocationName = "";
            if (__valCollect["pLoginLocName"] is string) LoginLocationName = __valCollect["pLoginLocName"].ToString();

            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentID"] is string) pAgentCode = __valCollect["pAgentID"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();

            if (__valCollect["pUsrId"] is string) pUsrId = __valCollect["pUsrId"].ToString();
            if (__valCollect["pUsrCName"] is string) pUsrCName = __valCollect["pUsrCName"].ToString();

            ReportInfo _info = new ReportInfo();
            var _lst = _info.GetRptMDCommFollow(pYearMth, pAgentCodeIn, pUsrId, pUsrCName);

            string isMask = _info.GetSysTable_ByItemCode("MDREPORT_MASK_AGENTNAME").Select(a => a.wValue).FirstOrDefault();
            //string isMask = StaticSysInfo.mSysTable.Where(a => a.wItemCode == "MDREPORT_MASK_AGENTNAME").Select(a => a.wValue).FirstOrDefault();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptMDCommRpt.xlsx";// Server.MapPath("~/ExcelTemplate/RptMDAssistTemp.xlsx");

            __excel = ExcelFile.Load(_templatePath);
            ExcelWorksheet _ws = __excel.Worksheets[0];

            //string _mainCompanyStr = _info.GetRptFnCompaniesStrByCompNoByLang(String.Empty, String.Empty, __compMainNo, pLangCode);
            _ws.Cells["B2"].Value = pYearMth;
            _ws.Cells["E2"].Value = LoginLocationName;
            _ws.Cells["H2"].Value = DateTime.Now.ToString(ConstantString.STR_DATEMINUTE);

            int startRow = 5;

            if (_lst.Count > 0) {
                var currentRow = startRow;
                string currentRowStr = currentRow.ToString();
                foreach (var rec in _lst) {

                    _ws.Cells["A" + currentRowStr].Value = rec.wTeamName;
                    _ws.Cells["B" + currentRowStr].Value = rec.wUsrName;
                    _ws.Cells["C" + currentRowStr].Value = rec.wUsrId;
                    _ws.Cells["D" + currentRowStr].Value = rec.wAgentCodeIn;
                    _ws.Cells["E" + currentRowStr].Value = rec.wAgentCode_Display;
                    _ws.Cells["F" + currentRowStr].Value = isMask == "Y" ? "***" : rec.wAgentName;
                    _ws.Cells["G" + currentRowStr].Value = rec.wStatus;
                    _ws.Cells["H" + currentRowStr].Value = rec.wIsComm;

                    currentRow++;
                    currentRowStr = currentRow.ToString();
                }
            } else {
                _ws.Cells["A" + startRow.ToString()].Value = Lang.txtMsgNoRecord;
            }

            return ExportExcelStream(__excel);
        }
    }
}
