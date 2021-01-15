using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 新會籍 OP#34731 Add 報表: 食津累數報表->月結總積分報表     
    ///  ExRptMembership
    /// </summary>
    public class ExRptMonthTotalPoint : BaseExcelReport, IExcelReport {

        public ExRptMonthTotalPoint(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            string _templatePath = __currDirectory + "ExcelTemplate\\RptMonthTotalPoint.xlsx";

            try {
                //*wcf start
                ReportInfo _info = new ReportInfo();
                List<GetRptMonthTotalPointResult> _allLst = new List<GetRptMonthTotalPointResult>();
                Dictionary<string, List<GetRptMonthTotalPointResult>> _dict = new Dictionary<string, List<GetRptMonthTotalPointResult>>();
                _allLst = _info.GetRptMonthTotalPoint(pYearMth);
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];

                if (pYearMth != "" && pYearMth.Length == 6) {
                    _tempWS.Cells["C2"].Value = pYearMth.Substring(0, 4) + "/" + pYearMth.Substring(4, 2);//週期
                }
                //_tempWS.Cells["D2"].Value = __compMainName;
                //_tempWS.Cells["F2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);

                int _sRow = 5;

                if (_allLst != null && _allLst.Count > 0) {
                    foreach (var _item in _allLst) {
                        _tempWS.Cells["B" + _sRow].Value = _item.YearMonth;     //月份
                        _tempWS.Cells["C" + _sRow].Value = _item.wDrinkGrp;     //積分類別
                        _tempWS.Cells["D" + _sRow].Value = _item.WynnCommon;    //通/永
                        _tempWS.Cells["E" + _sRow].Value = _item.wCurrCode;     //貨幣  
                        _tempWS.Cells["F" + _sRow].Value = (_item.TotalAmt == null || _item.TotalAmt == 0) ? null : ((decimal)_item.TotalAmt / 10000).ToString(ConstantString.STR_AMT_FORMAT);  //總額   
                        _tempWS.Cells["G" + _sRow].Value = _item.LocationGrp;   //地區

                        FormatCell(_tempWS, _sRow - 1);
                        _sRow++;
                    }
                } else {
                    _tempWS.Cells["B" + _sRow.ToString()].Value = Lang.txtMsgNoRecord;
                }
                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                // Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
        private void FormatCell(ExcelWorksheet ws, int currRow) {
            for (int i = 1; i < 7; i++) {//cols 
                ws.Rows[currRow].Cells[i].Style.Borders.SetBorders(MultipleBorders.All, Color.Black, LineStyle.Thin);
            }
        }
    }
}
