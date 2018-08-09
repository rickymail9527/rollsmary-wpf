using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    ///  62.戶口層級樹列表 (rpt link)
    ///  Export62RptAgentLevelLst
    /// </summary>
    public class ExRptAgentLevelLst : BaseExcelReport, IExcelReport {

        public ExRptAgentLevelLst(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pMonth = "";
            string pYear = "";

            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentID"] is string) pAgentCode = __valCollect["pAgentID"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();

            if (!String.IsNullOrWhiteSpace(pYearMth)) {
                pYear = pYearMth.Substring(0, 4);
                pMonth = pYearMth.Substring(4, 2);
            }
            ReportInfo _info = new ReportInfo();
            string __templatePath = __currDirectory + "ExcelTemplate\\RptAgentLevelLst.xlsx"; // Server.MapPath("~/ExcelTemplate/RptAgentLevelLst.xlsx");
            try {
                __excel.LoadXlsx(__templatePath, XlsxOptions.None);

                ExcelWorksheet _ws = __excel.Worksheets[0];
                //戶口層級樹列表
                _ws.Cells["A1"].Value = __compGroupName + Lang.typeRAGENTLEVELLSTRPT_Report;
                _ws.Cells["B2"].Value = String.IsNullOrEmpty(pAgentCName) && String.IsNullOrEmpty(pAgentCode) ?
                                            "[" + Lang.txtAgentNotFound + "]" : pAgentCName + "(" + pAgentCode + ")";
                _ws.Cells["B3"].Value = pYear + "-" + pMonth;
                _ws.Cells["D2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["D3"].Value = __compMainName;
                List<GetRptAgentLevelListResult> _lst = _info.GetAgentLeveList(pAgentCodeIn, pLineGrp, pMonth, pYear);
                int _startRow = 4;
                int firstAgentRow = _startRow;

                int prevColumn = 1;
                int MaxAgentLevel = 1;
                char startColumn = 'A';

                int _lstCount = _lst.Count();
                for (int i = 0; i < _lstCount; i++) {
                    var item = _lst.ElementAt(i);
                    //Check to prevent Null reference exception
                    if (!item.wColumn.HasValue)
                        continue;
                    if (item.wColumn.Value == prevColumn || item.wColumn.Value < prevColumn)
                        _startRow++;

                    string CellsLocation = (char)(startColumn - 1 + item.wColumn.Value) + _startRow.ToString();
                    _ws.Cells[CellsLocation].Value = item.wAgentCode_Display + "  " + item.wAgentName;

                    prevColumn = item.wColumn.Value;

                    //Check AgentLevel
                    if (item.wColumn > MaxAgentLevel)
                        MaxAgentLevel = item.wColumn.Value;
                }
                for (int i = 1; i <= MaxAgentLevel; i++) {
                    _ws.Cells[(char)(startColumn - 1 + i) + 4.ToString()].Value = Lang.global_txtLevel + " : " + i.ToString();
                    _ws.Cells[(char)(startColumn - 1 + i) + 4.ToString()].SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[(char)(startColumn - 1 + i) + 4.ToString()].Style.FillPattern.SetSolid(Color.LightGray);
                }

                var columnLengths = from record in _lst
                                    group record by record.wColumn into gs
                                    select new {
                                        Column = gs.Key,
                                        length = gs.Max(s => s.wAgentCode.Length + (s.wAgentName == null ? 0 : s.wAgentName.Length))
                                    };

                foreach (var column in columnLengths) {
                    _ws.Columns[column.Column.Value - 1].Width = (int)(column.length * 256 * 1.5f);
                }
                if (_lstCount == 0) {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
            }
            catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;
        }
    }
}