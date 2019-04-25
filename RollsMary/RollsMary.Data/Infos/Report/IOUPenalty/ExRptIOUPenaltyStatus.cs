using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.DataContext.StaticSysContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 43. M息現況報表 (罰息餘數記錄, 罰息歸還記錄)
    ///  Export43RptIOUPenaltyStatus
    /// </summary>
    public class ExRptIOUPenaltyStatus : BaseExcelReport, IExcelReport {

        public ExRptIOUPenaltyStatus(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pAgentName = "";
            string pPenaltyType = "";
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentName = __valCollect["pAgentCName"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pShowSettle"] is string) pShowReturn = __valCollect["pShowSettle"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pShowLineGrp"] is string) pShowLineGrp = __valCollect["pShowLineGrp"].ToString();
            if (__valCollect["pPenaltyType"] is string) pPenaltyType = __valCollect["pPenaltyType"].ToString();
            if (__valCollect["pShowSubLevel"] is string) pShowSubLevel = __valCollect["pShowSubLevel"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();


            string _templatePath = __currDirectory + "ExcelTemplate\\RptIOUPenaltyStatus.xlsx";
            //wcf start
            var rpt = new ReportInfo();
            List<GetRptIOUPenaltyStatusResult> _tmplst = new List<GetRptIOUPenaltyStatusResult>();
            List<GetRptIOUPenaltyStatusResult> _lst = new List<GetRptIOUPenaltyStatusResult>();
            //List<spqGetRptMLookUpResult> _countryName = __wcf.GetMLookUp().Where(q => q.wType == "COUNTRY").ToList();
            List<GetRptLookUpResult> _countryName = rpt.GetRptLookUpList("", "COUNTRY", "", "");

            string _year = pYearMth.Substring(0, 4);
            string _month = pYearMth.Substring(4, 2);
            _tmplst = rpt.GetIOUPenaltyStatus(pAgentCodeIn, _year, _month, pShowReturn, pLineGrp, pShowLineGrp, pPenaltyType, pShowSubLevel, pIncludeInactiveAccount);
            if (_tmplst.Count() > 0) {
                foreach (GetRptIOUPenaltyStatusResult _rec in _tmplst) {
                    if (!__isMacauTime && _rec.wSettleDate != null) {
                        _rec.wSettleDate = ((DateTime)_rec.wSettleDate).AddHours(-8).AddHours(__timeZoneDiff);
                        ((DateTime)_rec.wSettleDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wSettleDate)) ? 1 : 0);
                    }
                }
            }
            int _excelSheet = 0;
            __excel = ExcelFile.Load(_templatePath);
            ExcelWorksheet _ws = __excel.Worksheets[_excelSheet];
            if (_tmplst.Count > 0) {
                var _headerLst = _tmplst.GroupBy(p => new { p.wCompLocation, p.wCurrCode }).Select(g => g.First()).ToList();
                foreach (var _header in _headerLst) {
                    _ws = __excel.Worksheets[0];
                    string _sheetName = _countryName.Where(q => q.wCode == _header.wCompLocation).FirstOrDefault().wTitle + " - " + _header.wCurrCode;

                    if (_excelSheet > 0) {
                        _ws = __excel.Worksheets.AddCopy(_sheetName, _ws);
                    } else {
                        _ws.Name = _sheetName;
                    }
                    _excelSheet++;
                }

                _excelSheet = 0;

                foreach (var _header in _headerLst) {
                    _ws = __excel.Worksheets[_excelSheet];
                    _lst = _tmplst.Where(q => q.wCompLocation == _header.wCompLocation && q.wCurrCode == _header.wCurrCode).ToList();
                    _lst = (from e in _lst
                            orderby e.wAgentCode_Display, e.wAgentCode, e.wRefNo, e.wPenaltyRID, ((e.wRtnDate_Dtl.HasValue) ? __localDateTimeNow : e.wRtnDate_Dtl), e.wSettleRID
                            select e).ToList();

                    //M息現況報表
                    _ws.Cells["A1"].Value = __compGroupName;
                    _ws.Cells["A1"].Value += "(" + (pPenaltyType == "F" ? Lang.global_txtForeign : (pPenaltyType == "IOU" ? Lang.global_txtSpecialIOULoan : Lang.txtOperating)) + ")" + Lang.typeRIOUPENALTYSTARPT_Report + " (" + ((pShowReturn == "N") ? Lang.txtMRemainderRecord : Lang.txtMReturnRecord) + ")";
                    //_ws.Cells["A1"].Value += Lang.typeRIOUPENALTYSTARPT_Report + " (" + ((pShowReturn == "N") ? Lang.txtMRemainderRecord : Lang.txtMReturnRecord) + ")";
                    if (!String.IsNullOrEmpty(pAgentCodeIn)) {
                        pAgentCode = rpt.GetAgentByCodeIn(pAgentCodeIn).Select(x => x.wAgentCode ?? "").FirstOrDefault();
                    }
                    _ws.Cells["C2"].Value = (pAgentCode != "") ? (pAgentName + "(" + pAgentCode + ")") : Lang.global_txtAll;
                    _ws.Cells["K2"].Value = pYearMth;//2015/7/29 I -> K
                    _ws.Cells["Z2"].Value = __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ") + " (" + __compMainName + ")";

                    _ws.Cells["M2"].Value = Lang.wCurrCode + ":";
                    _ws.Cells["N2"].Value = _header.wCurrCode;

                    _ws.Cells["H2"].Value = (pShowSubLevel == "Y") ? Lang.txtUnderAgent : Lang.txtOwn;//2015/7/29 
                    //if (pShowReturn == "N")
                    //{
                    //    _ws.Columns["W"].Delete();
                    //    _ws.Columns["V"].Delete();
                    //    _ws.Columns["U"].Delete();
                    //}

                    int _startRowNum = 5;
                    long? _penaltyRID = null;

                    int _rowNum = _startRowNum;
                    string _rowNumStr = _rowNum.ToString();

                    List<int> _subSumRowList = new List<int>();
                    char[] _ALChars = "NOPZ".ToCharArray();
                    char[] _ALCharsM = "IKUV".ToCharArray(); // + AA
                    char[] _ALCharsSum = "IKV".ToCharArray();

                    foreach (var item in _lst) {
                        // Header
                        if (_penaltyRID != item.wPenaltyRID) {
                            _ws.Cells["A" + _rowNumStr].Value = item.wDisPerm;
                            _ws.Cells["B" + _rowNumStr].Value = item.wDisCur;
                            //_ws.Cells["C" + _rowNumStr].Value = item.wAgentCode;
                            _ws.Cells["C" + _rowNumStr].Value = item.wAgentCode_Display;
                            _ws.Cells["D" + _rowNumStr].Value = item.wAgentName;
                            _ws.Cells["E" + _rowNumStr].Value = item.wBorrower;
                            _ws.Cells["F" + _rowNumStr].Value = item.wSiteCName;
                            _ws.Cells["G" + _rowNumStr].Value = item.wRefNo;
                            _ws.Cells["H" + _rowNumStr].Value = (item.wCreateDate == null) ? "" : ((DateTime)item.wCreateDate).ToString(ConstantString.STR_DATE);
                            _ws.Cells["I" + _rowNumStr].Value = item.wIOUAmount;
                            _ws.Cells["J" + _rowNumStr].Value = (item.wPenaltyStartDate == null) ? "" : ((DateTime)item.wPenaltyStartDate).ToString(ConstantString.STR_DATE);
                            _ws.Cells["K" + _rowNumStr].Value = item.wRemainAmt;
                            _ws.Cells["L" + _rowNumStr].Value = item.wPassDays;
                            _ws.Cells["M" + _rowNumStr].Value = item.wPenaltyDays;
                            _ws.Cells["N" + _rowNumStr].Value = item.wTotPenalty;
                            _ws.Cells["O" + _rowNumStr].Value = item.wTotPenalty - item.wRemainPenalty;
                            _ws.Cells["P" + _rowNumStr].Value = item.wRemainPenalty;
                            _ws.Cells["Q" + _rowNumStr].Value = item.wYearMth;
                            _penaltyRID = item.wPenaltyRID;
                        }
                        // Settle
                        _ws.Cells["R" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells["T" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells["R" + _rowNumStr].Value = item.wSettleAmt;
                        _ws.Cells["S" + _rowNumStr].Value = (item.wSettleDate == null) ? "" : ((DateTime)item.wSettleDate).ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["T" + _rowNumStr].Value = item.wRemark;
                        // Detail
                        _ws.Cells["U" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells["AA" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells["U" + _rowNumStr].Value = item.wBFRemain_Dtl;
                        _ws.Cells["V" + _rowNumStr].Value = item.wRtnAmt_Dtl;
                        _ws.Cells["W" + _rowNumStr].Value = (item.wRtnDate_Dtl == null) ? "" : ((DateTime)item.wRtnDate_Dtl).ToString(ConstantString.STR_DATE);
                        _ws.Cells["X" + _rowNumStr].Value = item.wPenaltyDays_Dtl;
                        _ws.Cells["Y" + _rowNumStr].Value = item.wPenaltyRate_Dtl;
                        _ws.Cells["Z" + _rowNumStr].Value = item.wCurPenalty_Dtl;
                        _ws.Cells["AA" + _rowNumStr].Value = item.wRemainAmt_Dtl;
                        // For Filter
                        _ws.Cells["AC" + _rowNumStr].Value = item.wAgentCode_Display;
                        _ws.Cells["AD" + _rowNumStr].Value = item.wRefNo;

                        foreach (char _c in _ALChars) {
                            _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";
                        }

                        foreach (char _c in _ALCharsM) {
                            _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        }
                        _ws.Cells["AA" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells["AA" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";

                        //foreach (char _c in _ALCharsD) {
                        //    _ws.Cells[_c + _rowNumStr].Style.Font.Size = 8;
                        //}

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }

                    CellRange crr = _ws.Rows[_rowNum - 1].Cells;

                    crr["A"].Value = Lang.txtSum + ":";
                    foreach (char _c in _ALChars) {
                        crr[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRowNum, _rowNum - 1);
                        crr[_c.ToString()].Style.NumberFormat = "#,##0;-#,##0";
                        crr[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    }

                    foreach (char _c in _ALCharsSum) {
                        crr[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRowNum, _rowNum - 1);
                        crr[_c.ToString()].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        crr[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    }

                    // Hide wSiteCName if not 'F'
                    if (pPenaltyType != "F") {
                        _ws.Columns["F"].Hidden = true;
                        _ws.Cells["F4"].Value = "";
                    }
                    _excelSheet++;
                }
            } else {
                _ws = __excel.Worksheets[0];
                //M息現況報表
                _ws.Cells["A1"].Value = __compGroupName;
                _ws.Cells["A1"].Value += "(" + (pPenaltyType == "F" ? Lang.global_txtForeign : (pPenaltyType == "IOU" ? Lang.global_txtSpecialIOULoan : Lang.txtOperating)) + ")" + Lang.typeRIOUPENALTYSTARPT_Report + " (" + ((pShowReturn == "N") ? Lang.txtMRemainderRecord : Lang.txtMReturnRecord) + ")";
                //_ws.Cells["A1"].Value += Lang.typeRIOUPENALTYSTARPT_Report + " (" + ((pShowReturn == "N") ? Lang.txtMRemainderRecord : Lang.txtMReturnRecord) + ")";
                _ws.Cells["C2"].Value = (pAgentCode != "") ? (pAgentName + "(" + pAgentCode + ")") : Lang.global_txtAll;
                _ws.Cells["I2"].Value = pYearMth;
                _ws.Cells["Z2"].Value = __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");

                int _startRowNum = 5;

                _ws.Cells["A" + _startRowNum.ToString()].Value = Lang.txtMsgNoRecord;
            }
            //*/
            return ExportExcelStream(__excel);

            // return __streamArr;
        }
    }
}
