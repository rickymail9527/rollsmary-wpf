using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 2020-01-22 OP#42165 [新會籍] 行程積分  Add 報表:食津累數報表->行程積分報表
    ///  Export49RptFoodDrinkBF
    /// </summary>
    public class ExRptTripPoint : BaseExcelReport, IExcelReport {

        public ExRptTripPoint(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            //Input Parm
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pCurrCode"] is string) pCurrCode = __valCollect["pCurrCode"].ToString();

            //Path
            string _templatePath = __currDirectory + "ExcelTemplate\\RptTripPoint.xlsx"; 

            try {
                //Get Rpt Trip Point Data
                ReportInfo _info = new ReportInfo();
                List<GetRptTripPointResult> _allLst = new List<GetRptTripPointResult>();
               
                string _year = "", _month = "";
                if (pYearMth != "" && pYearMth.Length == 6) {
                    _year = pYearMth.Substring(0, 4);
                    _month = pYearMth.Substring(4, 2);
                }
                _allLst = _info.GetRptTripPoint(pAgentCodeIn, _year, _month, pCurrCode).ToList<GetRptTripPointResult>();

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];

                //Report Header
                _tempWS.Cells["B1"].Value = Lang.typeTRIPPOINTRPT_REPORT;
                _tempWS.Cells["C2"].Value = string.IsNullOrEmpty(pYearMth) ? Lang.txtAll : _year + "-" + _month;
                _tempWS.Cells["I2"].Value =  __localDateTimeNow.ToString("yyyy-MM-dd HH:mm");
                
                //Report Content
                int _sRow = 4;

                if (_allLst != null && _allLst.Count > 0) {
                    foreach (var _item in _allLst) {
                        _tempWS.Cells["B" + _sRow].Value = _item.wAgentCode_Display;
                        //_tempWS.Cells["B" + _sRow].Value = _item.wAgentCodeCName;
                        _tempWS.Cells["C" + _sRow].Value = _item.wYearMth;    
                        _tempWS.Cells["D" + _sRow].Value = ((decimal)_item.wTripPoint).ToString(ConstantString.STR_AMT_FORMAT);
                        _tempWS.Cells["E" + _sRow].Value = ((decimal)_item.wExp).ToString(ConstantString.STR_AMT_FORMAT);
                        _tempWS.Cells["F" + _sRow].Value = ((decimal)_item.wCurrTripPoint).ToString(ConstantString.STR_AMT_FORMAT);
                        _tempWS.Cells["G" + _sRow].Value = ((decimal)_item.wBalTripPoint).ToString(ConstantString.STR_AMT_FORMAT);
                        //_tempWS.Cells["F" + _sRow].Value = (_item.TotalAmt == null || _item.TotalAmt == 0) ? null : ((decimal)_item.TotalAmt / 10000).ToString(ConstantString.STR_AMT_FORMAT);  
                        _tempWS.Cells["H" + _sRow].Value = _item.wExpirePeriod;
                        _tempWS.Cells["I" + _sRow].Value = _item.wUpdDt;
                        _tempWS.Cells["J" + _sRow].Value = _item.wUpdByCName;

                        //Format
                        //FormatCell(_tempWS, _sRow - 1);
                        _tempWS.Cells["F" + _sRow].Style.Font.Weight = ExcelFont.BoldWeight;
                        _tempWS.Cells["F" + _sRow].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _tempWS.Cells["F" + _sRow].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(217, 217, 217), Color.FromArgb(217, 217, 217));

                        _tempWS.Cells["B" + _sRow].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                        _tempWS.Cells["H" + _sRow].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Medium);
                        _tempWS.Cells["J" + _sRow].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Medium);

                        _sRow++;
                    }

                   

                } else {
                    _tempWS.Cells["B" + _sRow.ToString()].Value = Lang.txtMsgNoRecord;

                    //Format
                    _tempWS.Cells["B" + _sRow].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _tempWS.Cells["J" + _sRow].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Medium);

                    _sRow++;
                }


                //Format
                _tempWS.Cells["B" + (_sRow - 1)].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Medium);
                _tempWS.Cells["C" + (_sRow - 1)].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Medium);
                _tempWS.Cells["D" + (_sRow - 1)].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Medium);
                _tempWS.Cells["E" + (_sRow - 1)].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Medium);
                _tempWS.Cells["F" + (_sRow - 1)].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Medium);
                _tempWS.Cells["G" + (_sRow - 1)].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Medium);
                _tempWS.Cells["H" + (_sRow - 1)].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Medium);
                _tempWS.Cells["I" + (_sRow - 1)].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Medium);
                _tempWS.Cells["J" + (_sRow - 1)].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Medium);


                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                //Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }

        //private void FormatCell(ExcelWorksheet ws, int currRow) {
        //    for (int i = 0; i < 9; i++) {//cols 
        //        ws.Rows[currRow].Cells[i].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
        //    }
        //}

    }
}
