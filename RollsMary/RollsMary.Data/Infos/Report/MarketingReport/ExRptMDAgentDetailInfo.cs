using System;
using System.Collections.Specialized;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Data.Infos.Report.OtherReport {
    class ExRptMDAgentDetailInfo : BaseExcelReport, IExcelReport {

        public ExRptMDAgentDetailInfo(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            string LoginLocationName = "";
            if (__valCollect["pLoginLocName"] is string) LoginLocationName = __valCollect["pLoginLocName"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentID"] is string) pAgentCode = __valCollect["pAgentID"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();



            ReportInfo _info = new ReportInfo();
            var _lst = _info.GetRptMDAgentDetailInfo(pAgentCodeIn, pIncludeInactiveAccount);

            string isMask = _info.GetSysTable_ByItemCode("MDREPORT_MASK_AGENTNAME").Select(a => a.wValue).FirstOrDefault();
            //string isMask = StaticSysInfo.mSysTable.Where(a => a.wItemCode == "MDREPORT_MASK_AGENTNAME").Select(a => a.wValue).FirstOrDefault();



            string _templatePath = __currDirectory + "ExcelTemplate\\RptMDAgentDetailInfo.xlsx";

            __excel = ExcelFile.Load(_templatePath);
            ExcelWorksheet _ws = __excel.Worksheets[0];

            _ws.Cells["B2"].Value = pAgentCodeIn == "" ? Lang.global_txtAllCustomer : pAgentCode;
            _ws.Cells["E2"].Value = LoginLocationName;
            _ws.Cells["H2"].Value = DateTime.Now.ToString(ConstantString.STR_DATEMINUTE);

            int startRow = 5;

            if (_lst.Count > 0) {
                var currentRow = startRow;
                string currentRowStr = currentRow.ToString();
                foreach (var rec in _lst) {

                    _ws.Cells["A" + currentRowStr].Value = rec.wAgentID;
                    _ws.Cells["B" + currentRowStr].Value = rec.wAgentCode;
                    _ws.Cells["C" + currentRowStr].Value = isMask == "Y" ? "***" : rec.wAgentName;
                    _ws.Cells["D" + currentRowStr].Value = rec.wType;
                    _ws.Cells["E" + currentRowStr].Value = rec.wAccountTypeStr;
                    _ws.Cells["F" + currentRowStr].Value = isMask == "Y" ? "***" : rec.wNickName;
                    _ws.Cells["G" + currentRowStr].Value = rec.wNationalityName;
                    _ws.Cells["H" + currentRowStr].Value = rec.wProvinceCName;
                    _ws.Cells["I" + currentRowStr].Value = rec.wCityCName;
                    _ws.Cells["J" + currentRowStr].Value = rec.wCountryCName;
                    _ws.Cells["K" + currentRowStr].Value = rec.wEmail == "Y" ? Lang.global_txtYes : Lang.global_txtNo;
                    _ws.Cells["L" + currentRowStr].Value = rec.wQQ == "Y" ? Lang.global_txtYes : Lang.global_txtNo;
                    _ws.Cells["M" + currentRowStr].Value = rec.wWeChat == "Y" ? Lang.global_txtYes : Lang.global_txtNo;
                    _ws.Cells["N" + currentRowStr].Value = rec.wWhatsapp == "Y" ? Lang.global_txtYes : Lang.global_txtNo;
                    _ws.Cells["O" + currentRowStr].Value = rec.wLine == "Y" ? Lang.global_txtYes : Lang.global_txtNo;
                    _ws.Cells["P" + currentRowStr].Value = rec.wDetailRemark;
                    _ws.Cells["Q" + currentRowStr].Value = rec.wAgentTeamName;
                    _ws.Cells["R" + currentRowStr].Value = rec.wAgentFollowCName;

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
