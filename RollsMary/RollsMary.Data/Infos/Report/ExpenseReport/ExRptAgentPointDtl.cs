using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using System;
using System.Collections.Specialized;

namespace RollsMary.Data.Infos.Report.ExpenseReport {
    public class ExRptAgentPointDtl : BaseExcelReport, IExcelReport {
        public ExRptAgentPointDtl(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();

            string _Path = __currDirectory + "ExcelTemplate\\RptAgentPointDtl.xlsx";
            try {
                ReportInfo _info = new ReportInfo();

                __excel.LoadXlsx(_Path, XlsxOptions.None);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                _ws.Cells["A2"].Value = Lang.txtYearMth + ": " + pYearMth;

                int _startRow = 7;

                //foreach (var item in collection) {
                _ws.Cells["A" + _startRow].Value = "";
                _ws.Cells["D" + _startRow].Value = "";
                _ws.Cells["E" + _startRow].Value = "";
                _ws.Cells["F" + _startRow].Value = "";
                _ws.Cells["G" + _startRow].Value = "";
                _ws.Cells["H" + _startRow].Value = "";
                _ws.Cells["I" + _startRow].Value = "";
                _ws.Cells["J" + _startRow].Value = "";
                _ws.Cells["K" + _startRow].Value = "";
                _ws.Cells["L" + _startRow].Value = "";
                _ws.Cells["M" + _startRow].Value = "";
                _ws.Cells["N" + _startRow].Value = "";

                FormatCell(_ws, _startRow - 1);
                _startRow++;
                //}


            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return ExportExcelStream(__excel);
        }


        private void FormatCell(ExcelWorksheet ws, int currRow) {
            //CellStyle _style1 = new CellStyle {
            //    VerticalAlignment = VerticalAlignmentStyle.Center,
            //    HorizontalAlignment = HorizontalAlignmentStyle.Left
            //};
            //_style1.Font = new ExcelFont {
            //    Name = "微軟正黑體",
            //    Size = 220
            //};
            for (int i = 0; i < 14; i++) {

                ws.Rows[currRow].Cells[i].SetBorders(MultipleBorders.Outside, System.Drawing.Color.Black, LineStyle.Thin);
                ws.Rows[currRow].Cells[i].Style.VerticalAlignment = VerticalAlignmentStyle.Center;

            }

            ws.Cells.GetSubrangeAbsolute(currRow, 0, currRow, 2).Merged = true;

        }
    }
}
