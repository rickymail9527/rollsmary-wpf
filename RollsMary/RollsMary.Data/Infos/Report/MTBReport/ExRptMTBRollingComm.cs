using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.SUNERP.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {
    public class ExRptMTBRollingComm : BaseExcelReport, IExcelReport {

        public ExRptMTBRollingComm(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentCode"] is string) pAgentCode = __valCollect["pAgentCode"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();

            try {
                string _templatePath = __currDirectory + "ExcelTemplate\\RptMTBRollingComm.xlsx";

                ReportInfo rptInfo = new ReportInfo();

                List<GetRptMTBRollingCommResult> _lst = rptInfo.GetRptMTBRollingComm(pAgentCodeIn, pYearMth);

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                _ws.Cells["D2"].Value = pAgentCodeIn == "" ? Lang.txtAll : pAgentCode;
                _ws.Cells["D3"].Value = pYearMth;

                if (_lst.Count > 0) {
                    int _StartRow = 5;

                    foreach (GetRptMTBRollingCommResult item in _lst.OrderBy(x => x.PitDate)) {
                        _ws.Cells["A" + _StartRow].Value = item.AdmissionID;
                        _ws.Cells["B" + _StartRow].Value = item.CurrCode;
                        _ws.Cells["C" + _StartRow].Value = item.Ratio.ToString(ConstantString.STR_PERCENT_FORMAT_SHORT);
                        _ws.Cells["D" + _StartRow].Value = item.wAgentCode;
                        _ws.Cells["E" + _StartRow].Value = item.wTelbCustomerID;
                        _ws.Cells["F" + _StartRow].Value = item.wCustCName;
                        _ws.Cells["G" + _StartRow].Value = item.PitDate;
                        _ws.Cells["H" + _StartRow].Value = FormatAmount(item.RollingC);
                        _ws.Cells["I" + _StartRow].Value = FormatAmount(item.RollingS);
                        _ws.Cells["J" + _StartRow].Value = FormatAmount(item.RollingI);
                        _ws.Cells["K" + _StartRow].Value = FormatAmount(item.RollingCI);
                        _ws.Cells["L" + _StartRow].Value = FormatAmount(item.Rolling);
                        _ws.Cells["M" + _StartRow].Value = item.CommRate.ToString(ConstantString.STR_PERCENT_FORMAT_SHORT);
                        _ws.Cells["N" + _StartRow].Value = FormatAmount(item.Commission);

                        _StartRow++;

                    }

                    //SetRowStyle(_ws, _StartRow - 1, true, 20);
                }

                return ExportExcelStream(__excel);

            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }

        private decimal FormatAmount(decimal? pValue) {

            decimal _rtn = 0;
            if (pValue != null)
                _rtn = pValue.Value / 10000;
            return _rtn;
        }

        private void SetRowStyle(ExcelWorksheet pWS, int pCurRow, bool pIsBottom, int pTotCol) {
            pWS.Cells[pCurRow - 1, 5].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
            pWS.Cells[pCurRow - 1, 10].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
            pWS.Cells[pCurRow - 1, 12].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
            pWS.Cells[pCurRow - 1, 13].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;

            for (int i = 0; i <= pTotCol; i++) {
                pWS.Cells[pCurRow - 1, i].Style.Borders.SetBorders(MultipleBorders.Outside, System.Drawing.Color.Black, LineStyle.Thin);

                if (i == 0) pWS.Cells[pCurRow - 1, i].Style.Borders.SetBorders(MultipleBorders.Left, System.Drawing.Color.Black, LineStyle.Medium);
                if (i == pTotCol) pWS.Cells[pCurRow - 1, i].Style.Borders.SetBorders(MultipleBorders.Right, System.Drawing.Color.Black, LineStyle.Medium);
                if (pIsBottom) pWS.Cells[pCurRow - 1, i].Style.Borders.SetBorders(MultipleBorders.Bottom, System.Drawing.Color.Black, LineStyle.Medium);
            }
        }


    }


}