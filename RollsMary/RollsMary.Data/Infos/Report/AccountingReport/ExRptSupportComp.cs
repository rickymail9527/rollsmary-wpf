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
    public class ExRptSupportComp : BaseExcelReport, IExcelReport {
        public ExRptSupportComp(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            string pLocationGrp = "";
            string pGroup = "";
            string pYearMth = "";
            char pStatus = 'A';

            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pGroup"] is string) pGroup = __valCollect["pGroup"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptAccountingSupportComp.xlsx";

            try {

                ReportInfo _info = new ReportInfo();
               
                List<GetAccountingIncomeResult> Lst = new List<GetAccountingIncomeResult>();

                Lst = _info.GetRptAccountingIncome(pLocationGrp,  pGroup,  pYearMth, pStatus);
                Lst = _info.GetRptAccountingIncome(pLocationGrp, pGroup, pYearMth, pStatus);

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                if (Lst != null && !Lst.Count.Equals(0)) {

                    #region 賬房
                    //Set report info 
                    _ws.Cells["A1"].Value = Lang.typeRACCOUNTINGSUPPORTCOMP_Report;
                    _ws.Cells["B2"].Value = pYearMth;
                    _ws.Cells["B3"].Value = _info.GetRptFnLocationGrpCName(pLocationGrp);
                    _ws.Cells["J2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                    _ws.Cells["J3"].Value = __compMainName;

                    //set 賬房 col and row color and border 
                    for (int i = 0; i < 4; i++) {
                        _ws.Cells[4, i].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(230, 184, 183), Color.FromArgb(230, 184, 183));
                        _ws.Cells[4, i].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[5, i].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);

                        _ws.Cells[4, i].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Medium);
                        _ws.Cells[5, i].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Medium);
                    }
                    _ws.Cells["A5"].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _ws.Cells["A6"].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);

                    _ws.Cells["D5"].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Medium);
                    _ws.Cells["D6"].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Medium);

                    _ws.Cells["D6"].Style.Font.Weight = ExcelFont.BoldWeight;

                    // set 支援場館(水錢) start and current col & row 
                    var _tipsWaterFreqStartNCurrentRow = 7;
                    var _tipsWaterFreqStartNCurrentCol = 1;

                    List<GetAccountingIncomeResult> _tipsWaterFreqLst = Lst.Where(x => x.wAccountingIncomeItemType == "TIPS_WATER_FREQ").OrderBy(x => x.wSortSeq).ToList();

                    //賬房 有支援次數
                    var _totalSupFreq = _tipsWaterFreqLst.Sum(x => x.wAmt);


                    //賬房 無支援次數
                    decimal _totalNoneSupFreq = 0;
                    if (Lst.Any(x => x.wAccountingIncomeItemType == "TIPS_WATER")) {
                        _totalNoneSupFreq = Lst.Where(x => x.wAccountingIncomeItemType == "TIPS_WATER").Select(x => x.wAmt).FirstOrDefault();
                    }

                    // set _tipsWaterFreq to 賬房(有支援次數)
                    _ws.Cells[5, 1].Value = _totalSupFreq;
                    _ws.Cells[5, 2].Value = _totalNoneSupFreq;
                    _ws.Cells[5, 3].Value = _totalSupFreq + _totalNoneSupFreq;
                    #endregion


                    #region 支援場館(水錢)
                    _ws.Cells[_tipsWaterFreqStartNCurrentRow, _tipsWaterFreqStartNCurrentCol - 1].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(252, 213, 180), Color.FromArgb(252, 213, 180));
                    _ws.Cells[_tipsWaterFreqStartNCurrentRow, _tipsWaterFreqStartNCurrentCol-1].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tipsWaterFreqStartNCurrentRow, _tipsWaterFreqStartNCurrentCol - 1].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _ws.Cells[_tipsWaterFreqStartNCurrentRow, _tipsWaterFreqStartNCurrentCol - 1].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Medium);
                    _ws.Cells[_tipsWaterFreqStartNCurrentRow+1, _tipsWaterFreqStartNCurrentCol - 1].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _ws.Cells[_tipsWaterFreqStartNCurrentRow + 1, _tipsWaterFreqStartNCurrentCol - 1].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Medium);
                    // loop _tipsWaterFreq to 支援場館(水錢)
                    foreach (GetAccountingIncomeResult _tipsWaterFreq in _tipsWaterFreqLst) {
                        _ws.Cells[_tipsWaterFreqStartNCurrentRow, _tipsWaterFreqStartNCurrentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(252, 213, 180), Color.FromArgb(252, 213, 180));
                        _ws.Cells[_tipsWaterFreqStartNCurrentRow, _tipsWaterFreqStartNCurrentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_tipsWaterFreqStartNCurrentRow+1, _tipsWaterFreqStartNCurrentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_tipsWaterFreqStartNCurrentRow + 1, _tipsWaterFreqStartNCurrentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Medium);
                        _ws.Cells[_tipsWaterFreqStartNCurrentRow, _tipsWaterFreqStartNCurrentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Medium);

                        _ws.Cells[_tipsWaterFreqStartNCurrentRow, _tipsWaterFreqStartNCurrentCol].Value = _tipsWaterFreq.wCompName;
                        _ws.Cells[_tipsWaterFreqStartNCurrentRow + 1, _tipsWaterFreqStartNCurrentCol].Value = _tipsWaterFreq.wAmt;
                        _tipsWaterFreqStartNCurrentCol++;
                    }

                    _ws.Cells[_tipsWaterFreqStartNCurrentRow, _tipsWaterFreqStartNCurrentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(252, 213, 180), Color.FromArgb(252, 213, 180));
                    _ws.Cells[_tipsWaterFreqStartNCurrentRow, _tipsWaterFreqStartNCurrentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tipsWaterFreqStartNCurrentRow, _tipsWaterFreqStartNCurrentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _ws.Cells[_tipsWaterFreqStartNCurrentRow, _tipsWaterFreqStartNCurrentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Medium);
                    _ws.Cells[_tipsWaterFreqStartNCurrentRow, _tipsWaterFreqStartNCurrentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Medium);
                    _ws.Cells[_tipsWaterFreqStartNCurrentRow + 1, _tipsWaterFreqStartNCurrentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Medium);
                    _ws.Cells[_tipsWaterFreqStartNCurrentRow + 1, _tipsWaterFreqStartNCurrentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _ws.Cells[_tipsWaterFreqStartNCurrentRow + 1, _tipsWaterFreqStartNCurrentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Medium);
                    // sum _tipsWaterFreq
                    _ws.Cells[_tipsWaterFreqStartNCurrentRow, _tipsWaterFreqStartNCurrentCol].Value = "支援總次數";
                    _ws.Cells[_tipsWaterFreqStartNCurrentRow, _tipsWaterFreqStartNCurrentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tipsWaterFreqStartNCurrentRow + 1, _tipsWaterFreqStartNCurrentCol].Value = _totalSupFreq;
                    _ws.Cells[_tipsWaterFreqStartNCurrentRow+1, _tipsWaterFreqStartNCurrentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    #endregion




                }
                else {
                    _ws.Cells["A" + 5].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
            }
            catch (Exception ex) {
                //Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}

