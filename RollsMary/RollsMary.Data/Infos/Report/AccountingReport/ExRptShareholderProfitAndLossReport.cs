using RollsMary.Share.Resources;
using RollsMary.Share.Global.Constants;
using RollsMary.Data.DataContext.ReportContext;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share;


namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 股東盈虧報表   
    /// </summary>
    public class ExRptShareholderProfitAndLossReport : BaseExcelReport, IExcelReport {

        public ExRptShareholderProfitAndLossReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            if (__valCollect["pDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pDate"]);


            string _templatePath = __currDirectory + "ExcelTemplate\\RptAccountingShareholderProfitAndLoss.xlsx";

            try {

                ReportInfo _info = new ReportInfo();
                List<GetRptAccountingShareholderProfitAndLossResult> _lst = _info.GetRptAccountingShareholderProfitAndLoss(pFDate);

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                _ws.Cells["A1"].Value = Lang.typeRSHAREHOLDERPROFITANDLOSSREPORT_Report;
                _ws.Cells["B2"].Value = pFDate == null ? "" : (pFDate.Value.ToString("yyyy-MM-dd"));
                _ws.Cells["B3"].Value = _info.GetRptFnLocationGrpCName(pLocationGrp);
                _ws.Cells["J2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["J3"].Value = __compMainName;

                int _startCurrentRow = 6;


                int _currentRow = _startCurrentRow;
                string _stringFormat_Dec2 = "$#,##0.00;[Red]-$#,##0.00";
                string _stringFormat_Dec3 = "$#,##0.00;[Red]-$#,##0.000";
                string _stringFormat_Dec4 = "$#,##0.00;[Red]-$#,##0.0000";


                if (_lst != null && _lst.Count() > 0) {
                    foreach (GetRptAccountingShareholderProfitAndLossResult _rc in _lst.Where(q => q.wRptSection == "DTL").OrderBy(s => s.wAgentCode_Old).ToList()) {
                        _ws.Cells["B" + _currentRow].Value = _rc.wAgentCode_Old;
                        _ws.Cells["C" + _currentRow].Value = _rc.wAgentCName;

                        //股數
                        _ws.Cells["D" + _currentRow].Value = _rc.wAgentShareMultiple;
                        _ws.Cells["D" + _currentRow].Style.NumberFormat = "#,##0";

                        //按業積比例應佔股數
                        _ws.Cells["E" + _currentRow].Value = "--";

                        //分紅金額
                        _ws.Cells["F" + _currentRow].Value = _rc.wDividendsAmt;
                        _ws.Cells["F" + _currentRow].Style.NumberFormat = _stringFormat_Dec2;

                        //轉碼倍數
                        _ws.Cells["G" + _currentRow].Value = _rc.wAgentRollingMultiple;
                        _ws.Cells["G" + _currentRow].Style.NumberFormat = "#,##0.00";

                        //原可得分紅(比例)
                        _ws.Cells["H" + _currentRow].Value = _rc.wOrgDividendsRate;
                        _ws.Cells["H" + _currentRow].Style.NumberFormat = "##0.00%";

                        //可得分紅(比例)
                        _ws.Cells["I" + _currentRow].Value = _rc.wDividendsRate;
                        _ws.Cells["I" + _currentRow].Style.NumberFormat = "##0.00%";

                        //分紅業績獎賞(比例)
                        _ws.Cells["J" + _currentRow].Value = _rc.wExtraBonusRate;
                        _ws.Cells["J" + _currentRow].Style.NumberFormat = "##0.00%";

                        //實可得分紅(比例)
                        _ws.Cells["K" + _currentRow].Value = _rc.wRealDividendsRate;
                        _ws.Cells["K" + _currentRow].Style.NumberFormat = "##0.00%";

                        //扣減轉碼不達標後實收分紅金額                        
                        _ws.Cells["L" + _currentRow].Value = _rc.wDividends;
                        _ws.Cells["L" + _currentRow].Style.NumberFormat = _stringFormat_Dec3;

                        //分紅業績獎賞
                        _ws.Cells["M" + _currentRow].Value = _rc.wExtraBonus;
                        _ws.Cells["M" + _currentRow].Style.NumberFormat = _stringFormat_Dec3;

                        //收過期M息
                        _ws.Cells["N" + _currentRow].Value = 0;
                        _ws.Cells["N" + _currentRow].Style.NumberFormat = _stringFormat_Dec3;

                        //付過期M息
                        _ws.Cells["O" + _currentRow].Value = _rc.wIOUPenality;
                        _ws.Cells["O" + _currentRow].Style.NumberFormat = _stringFormat_Dec3;

                        //實收金額
                        _ws.Cells["P" + _currentRow].Value = _rc.wNetBalance;
                        _ws.Cells["P" + _currentRow].Style.NumberFormat = _stringFormat_Dec3;

                        //實收之佣金差額數
                        _ws.Cells["Q" + _currentRow].Value = _rc.wNetCommDiff;
                        _ws.Cells["Q" + _currentRow].Style.NumberFormat = _stringFormat_Dec3;

                        //應收/付盈虧為
                        _ws.Cells["R" + _currentRow].Value = _rc.wProfitAndLossAmt;
                        _ws.Cells["R" + _currentRow].Style.NumberFormat = _stringFormat_Dec3;

                        //扣減金額
                        _ws.Cells["S" + _currentRow].Value = _rc.wProfitAndLossAmt;
                        _ws.Cells["S" + _currentRow].Style.NumberFormat = _stringFormat_Dec4;

                        _currentRow++;
                    }

                    foreach (GetRptAccountingShareholderProfitAndLossResult _rc in _lst.Where(q => q.wRptSection == "DTL_EXTRA").OrderBy(s => s.wAgentCode_Old).ToList()) {
                        CellStyle _tmpStyle = new CellStyle();
                        _tmpStyle.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _tmpStyle.VerticalAlignment = VerticalAlignmentStyle.Center;
                        _tmpStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.Thistle, Color.Thistle);
                        _tmpStyle.WrapText = true;

                        CellRange _mergedRange = _ws.Cells.GetSubrangeAbsolute(_currentRow - 1, 1, _currentRow - 1, 2);
                        _mergedRange.Merged = true;
                        _mergedRange.Value = _rc.wAgentCName;
                        _mergedRange.Style = _tmpStyle;

                        CellStyle _tmpStyle_BackColor = new CellStyle();
                        _tmpStyle_BackColor.FillPattern.SetPattern(FillPatternStyle.Solid, Color.Thistle, Color.Thistle);



                        CellRange _mergedRange_BackColor = _ws.Cells.GetSubrangeAbsolute(_currentRow - 1, 3, _currentRow - 1, 18);
                        _mergedRange_BackColor.Style = _tmpStyle_BackColor;

                        //股數
                        _ws.Cells["D" + _currentRow].Value = _rc.wAgentShareMultiple;
                        _ws.Cells["D" + _currentRow].Style.NumberFormat = "#,##0";

                        //按業積比例應佔股數
                        _ws.Cells["E" + _currentRow].Value = "--";

                        //分紅金額
                        _ws.Cells["F" + _currentRow].Value = _rc.wDividendsAmt;
                        _ws.Cells["F" + _currentRow].Style.NumberFormat = _stringFormat_Dec2;

                        //轉碼倍數
                        _ws.Cells["G" + _currentRow].Value = _rc.wAgentRollingMultiple;
                        _ws.Cells["G" + _currentRow].Style.NumberFormat = "#,##0.00";

                        //原可得分紅(比例)
                        _ws.Cells["H" + _currentRow].Value = _rc.wOrgDividendsRate;
                        _ws.Cells["H" + _currentRow].Style.NumberFormat = "##0.00%";

                        //可得分紅(比例)
                        _ws.Cells["I" + _currentRow].Value = _rc.wDividendsRate;
                        _ws.Cells["I" + _currentRow].Style.NumberFormat = "##0.00%";

                        //分紅業績獎賞(比例)
                        _ws.Cells["J" + _currentRow].Value = _rc.wExtraBonusRate;
                        _ws.Cells["J" + _currentRow].Style.NumberFormat = "##0.00%";

                        //實可得分紅(比例)
                        _ws.Cells["K" + _currentRow].Value = _rc.wRealDividendsRate;
                        _ws.Cells["K" + _currentRow].Style.NumberFormat = "##0.00%";

                        //扣減轉碼不達標後實收分紅金額
                        _ws.Cells["L" + _currentRow].Value = _rc.wDividends;
                        _ws.Cells["L" + _currentRow].Style.NumberFormat = _stringFormat_Dec3;

                        //分紅業績獎賞
                        _ws.Cells["M" + _currentRow].Value = _rc.wExtraBonus;
                        _ws.Cells["M" + _currentRow].Style.NumberFormat = _stringFormat_Dec3;

                        //收過期M息
                        _ws.Cells["N" + _currentRow].Value = 0;
                        _ws.Cells["N" + _currentRow].Style.NumberFormat = _stringFormat_Dec3;

                        //付過期M息
                        _ws.Cells["O" + _currentRow].Value = _rc.wIOUPenality;
                        _ws.Cells["O" + _currentRow].Style.NumberFormat = _stringFormat_Dec3;

                        //實收金額
                        _ws.Cells["P" + _currentRow].Value = _rc.wNetBalance;
                        _ws.Cells["P" + _currentRow].Style.NumberFormat = _stringFormat_Dec3;

                        //實收之佣金差額數
                        _ws.Cells["Q" + _currentRow].Value = _rc.wNetCommDiff;
                        _ws.Cells["Q" + _currentRow].Style.NumberFormat = _stringFormat_Dec3;

                        //應收/付盈虧為
                        _ws.Cells["R" + _currentRow].Value = _rc.wProfitAndLossAmt;
                        _ws.Cells["R" + _currentRow].Style.NumberFormat = _stringFormat_Dec3;

                        //扣減金額
                        _ws.Cells["S" + _currentRow].Value = _rc.wProfitAndLossAmt;
                        _ws.Cells["S" + _currentRow].Style.NumberFormat = _stringFormat_Dec4;

                        _currentRow++;
                    }

                    //Total
                    foreach (GetRptAccountingShareholderProfitAndLossResult _rc in _lst.Where(q => q.wRptSection == "TOTAL").ToList()) {
                        CellStyle _tmpStyle = new CellStyle();
                        _tmpStyle.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _tmpStyle.VerticalAlignment = VerticalAlignmentStyle.Center;
                        _tmpStyle.WrapText = true;
                        _tmpStyle.Font.Weight = ExcelFont.BoldWeight;

                        CellRange _mergedRange = _ws.Cells.GetSubrangeAbsolute(_currentRow - 1, 1, _currentRow - 1, 2);
                        _mergedRange.Merged = true;
                        _mergedRange.Value = Lang.txtOrgDividendsAmt;
                        _mergedRange.Style = _tmpStyle;


                        //股數
                        _ws.Cells["D" + _currentRow].Value = _rc.wAgentShareMultiple;
                        _ws.Cells["D" + _currentRow].Style.NumberFormat = "#,##0";
                        _ws.Cells["D" + _currentRow].Style.Font.Weight = ExcelFont.BoldWeight;

                        //分紅金額
                        _ws.Cells["F" + _currentRow].Value = _rc.wDividendsAmt;
                        _ws.Cells["F" + _currentRow].Style.NumberFormat = _stringFormat_Dec4;
                        _ws.Cells["F" + _currentRow].Style.Font.Weight = ExcelFont.BoldWeight;

                        //扣減轉碼不達標後實收分紅金額
                        _ws.Cells["L" + _currentRow].Value = _rc.wDividends;
                        _ws.Cells["L" + _currentRow].Style.NumberFormat = _stringFormat_Dec4;
                        _ws.Cells["L" + _currentRow].Style.Font.Weight = ExcelFont.BoldWeight;

                        //分紅業績獎賞
                        _ws.Cells["M" + _currentRow].Value = _rc.wExtraBonus;
                        _ws.Cells["M" + _currentRow].Style.NumberFormat = _stringFormat_Dec4;
                        _ws.Cells["M" + _currentRow].Style.Font.Weight = ExcelFont.BoldWeight;

                        //收過期M息
                        _ws.Cells["N" + _currentRow].Value = 0;
                        _ws.Cells["N" + _currentRow].Style.NumberFormat = _stringFormat_Dec4;
                        _ws.Cells["N" + _currentRow].Style.Font.Weight = ExcelFont.BoldWeight;

                        //付過期M息
                        _ws.Cells["O" + _currentRow].Value = _rc.wIOUPenality;
                        _ws.Cells["O" + _currentRow].Style.NumberFormat = _stringFormat_Dec4;
                        _ws.Cells["O" + _currentRow].Style.Font.Weight = ExcelFont.BoldWeight;

                        //實收金額
                        _ws.Cells["P" + _currentRow].Value = _rc.wNetBalance;
                        _ws.Cells["P" + _currentRow].Style.NumberFormat = _stringFormat_Dec4;
                        _ws.Cells["P" + _currentRow].Style.Font.Weight = ExcelFont.BoldWeight;

                        //實收之佣金差額數
                        _ws.Cells["Q" + _currentRow].Value = _rc.wNetCommDiff;
                        _ws.Cells["Q" + _currentRow].Style.NumberFormat = _stringFormat_Dec3;
                        _ws.Cells["Q" + _currentRow].Style.Font.Weight = ExcelFont.BoldWeight;

                        //應收/付盈虧為
                        _ws.Cells["R" + _currentRow].Value = _rc.wProfitAndLossAmt;
                        _ws.Cells["R" + _currentRow].Style.NumberFormat = _stringFormat_Dec3;
                        _ws.Cells["R" + _currentRow].Style.Font.Weight = ExcelFont.BoldWeight;

                        //扣減金額
                        _ws.Cells["S" + _currentRow].Value = _rc.wProfitAndLossAmt;
                        _ws.Cells["S" + _currentRow].Style.NumberFormat = _stringFormat_Dec4;
                        _ws.Cells["S" + _currentRow].Style.Font.Weight = ExcelFont.BoldWeight;

                        CellStyle _tmpStyle_TT = new CellStyle();
                        _tmpStyle_TT.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _tmpStyle_TT.VerticalAlignment = VerticalAlignmentStyle.Center;
                        _tmpStyle_TT.WrapText = true;
                        _tmpStyle_TT.Font = _ws.Cells["S" + _currentRow].Style.Font;
                        _tmpStyle_TT.Font.Size = _ws.Cells["S" + _currentRow].Style.Font.Size;
                        _tmpStyle_TT.NumberFormat = _stringFormat_Dec4;
                        _tmpStyle_TT.Font.Weight = ExcelFont.BoldWeight;

                        CellRange _mergedRange_TT = _ws.Cells.GetSubrangeAbsolute(_currentRow - 1, 19, _currentRow - 1, 20);
                        _mergedRange_TT.Merged = true;
                        _mergedRange_TT.Value = _rc.wDividendsAmt - _rc.wNetBalance + _rc.wDeductAmt + _rc.wIOUPenality + _rc.wExtraBonus;
                        _mergedRange_TT.Style = _tmpStyle_TT;

                    }

                    _currentRow ++;
                    CellStyle _tmpStyle_Summary = new CellStyle();
                    _tmpStyle_Summary.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _tmpStyle_Summary.VerticalAlignment = VerticalAlignmentStyle.Center;
                    _tmpStyle_Summary.WrapText = true;
                    _tmpStyle_Summary.Font.Weight = ExcelFont.BoldWeight;

                    //分紅業績獎賞股數
                    CellRange _mergedRange_Summary = _ws.Cells.GetSubrangeAbsolute(_currentRow - 1, 1, _currentRow - 1, 2);
                    _mergedRange_Summary.Merged = true;
                    _mergedRange_Summary.Value = Lang.txtAchievementDividends;
                    _mergedRange_Summary.Style = _tmpStyle_Summary;
                                        
                    _ws.Cells["D" + _currentRow].Value = _lst.Where(q => q.wRptSection == "DTL" || q.wRptSection == "DTL_EXTRA").Sum(s => s.wAgentShareMultiple * s.wExtraBonusRate);
                    _ws.Cells["D" + _currentRow].Style.NumberFormat = "#,##0.00";

                    // Remarks (1, 2 and 3)
                    CellStyle _tmpStyle_Remark = new CellStyle();
                    _tmpStyle_Remark.HorizontalAlignment = HorizontalAlignmentStyle.Left;
                    _tmpStyle_Remark.VerticalAlignment = VerticalAlignmentStyle.Center;                   

                    _currentRow += 3;
                    _ws.Cells["A" + _currentRow].Value = Lang.txtAccountingShareholderProfitAndLossRemark1;
                    _ws.Cells["A" + _currentRow].Style = _tmpStyle_Remark;

                    _currentRow++;
                    _ws.Cells["A" + _currentRow].Value = Lang.txtAccountingShareholderProfitAndLossRemark2;
                    _ws.Cells["A" + _currentRow].Style = _tmpStyle_Remark;

                    _currentRow++;
                    _ws.Cells["A" + _currentRow].Value = Lang.txtAccountingShareholderProfitAndLossRemark3;
                    _ws.Cells["A" + _currentRow].Style = _tmpStyle_Remark;

                } else {
                    _ws.Cells["A" + _startCurrentRow].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                //Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}