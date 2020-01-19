using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.DataContext.StaticSysContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 2020-01-17 OP#36164,拆息明細現況報表
    ///  ExRptSplitIOUPenaltyStatus
    /// </summary>
    public class ExRptSplitIOUPenaltyStatus : BaseExcelReport, IExcelReport {

        public ExRptSplitIOUPenaltyStatus(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pAgentName = "";
            string pPenaltyType = "";
            DateTime? pCutOffDate = new DateTime(1900, 1, 1);
            string pPreviewSettle = "";
            string pShowPenaltyOpt = "";
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentName = __valCollect["pAgentCName"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pCutOffDate"] is string) pCutOffDate = Utils.StringToDateTime(__valCollect["pCutOffDate"].ToString());
            if (__valCollect["pShowSettle"] is string) pShowReturn = __valCollect["pShowSettle"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pShowLineGrp"] is string) pShowLineGrp = __valCollect["pShowLineGrp"].ToString();
            if (__valCollect["pPenaltyType"] is string) pPenaltyType = __valCollect["pPenaltyType"].ToString();
            if (__valCollect["pShowSubLevel"] is string) pShowSubLevel = __valCollect["pShowSubLevel"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();
            if (__valCollect["pPreviewSettle"] is string) pPreviewSettle = __valCollect["pPreviewSettle"].ToString();
            if (__valCollect["pShowPenaltyOpt"] is string) pShowPenaltyOpt = __valCollect["pShowPenaltyOpt"].ToString();


            string _templatePath = __currDirectory + "ExcelTemplate\\RptSplitIOUPenaltyStatus.xlsx";
            //wcf start
            var rpt = new ReportInfo();
            List<TestGetRptSplitIOUPenaltyStatusResult> _tmplst = new List<TestGetRptSplitIOUPenaltyStatusResult>();
            List<TestGetRptSplitIOUPenaltyStatusResult> _lst = new List<TestGetRptSplitIOUPenaltyStatusResult>();
            List<TestGetRptSplitIOUPenaltyStatusResult> _penaltyelst = new List<TestGetRptSplitIOUPenaltyStatusResult>();
            List<TestGetRptSplitIOUPenaltyStatusResult> _upLvllst = new List<TestGetRptSplitIOUPenaltyStatusResult>();
            List<TestGetRptSplitIOUPenaltyStatusResult> _freezelst = new List<TestGetRptSplitIOUPenaltyStatusResult>();
            List<GetRptLookUpResult> _countryName = rpt.GetRptLookUpList("", "COUNTRY", "", "");

            string _year = "";
            string _month = "";
            if (pYearMth.Length == 6) {
                _year = pYearMth.Substring(0, 4);
                _month = pYearMth.Substring(4, 2);
            }
            string _pFDate = (pFDate == null) ? "" : ((DateTime)pFDate).ToString("yyyy-MM-dd");
            string _pTDate = (pTDate == null) ? "" : ((DateTime)pTDate).ToString("yyyy-MM-dd");
            _tmplst = rpt.GetRptSplitIOUPenaltyStatus(pAgentCodeIn, _year, _month, pFDate, pTDate, pCutOffDate, pShowReturn, pLineGrp, pShowLineGrp, pPenaltyType, pShowSubLevel, pPreviewSettle, pShowPenaltyOpt, pIncludeInactiveAccount);
            if (_tmplst.Count() > 0) {
                foreach (TestGetRptSplitIOUPenaltyStatusResult _rec in _tmplst) {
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
                            orderby e.wPenaltyRID, e.wRecType descending, e.wAgentCode_Display, e.wAgentCName, e.wRefNo, ((e.wSettleDate.HasValue) ? __localDateTimeNow : e.wSettleDate), e.wSettleRID
                            select e).ToList();


                    _ws.Cells["A1"].Value = __compGroupName;
                    _ws.Cells["A1"].Value += "(" + (pPenaltyType == "F" ? Lang.global_txtForeign : (pPenaltyType == "IOU" ? Lang.global_txtSpecialIOULoan : Lang.txtOperating)) + ")" + Lang.typeRSPLITIOUPENALTYSTATUS_Report + " (" + ((pShowReturn == "N") ? Lang.txtMRemainderRecord : Lang.txtMReturnRecord) + ")";
                    //_ws.Cells["A1"].Value += Lang.typeRIOUPENALTYSTARPT_Report + " (" + ((pShowReturn == "N") ? Lang.txtMRemainderRecord : Lang.txtMReturnRecord) + ")";
                    if (!String.IsNullOrEmpty(pAgentCodeIn)) {
                        pAgentCode = rpt.GetAgentByCodeIn(pAgentCodeIn).Select(x => x.wAgentCode ?? "").FirstOrDefault();
                    }
                    _ws.Cells["B2"].Value = (pAgentCode != "") ? (pAgentName + "(" + pAgentCode + ")") : Lang.global_txtAll;
                    _ws.Cells["E2"].Value = (pShowSubLevel == "Y") ? Lang.txtUnderAgent : Lang.txtOwn;
                    if (pYearMth.Length == 6) {
                        _ws.Cells["G2"].Value = Lang.wYearMth + ":";
                        _ws.Cells["H2"].Value = pYearMth;
                    } else {
                        _ws.Cells["G2"].Value = Lang.global_txtDatePeriod + ":";
                        _ws.Cells["H2"].Value = _pFDate + Lang.global_txtTo + _pTDate;
                    }
                    _ws.Cells["K2"].Value = Lang.wCurrCode + ":";
                    _ws.Cells["L2"].Value = _header.wCurrCode;
                    _ws.Cells["AJ2"].Value = __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ") + " (" + __compMainName + ")";


                    int _startRowNum = 5;
                    long? _penaltyRID = null;

                    int upLvlcount = 0;
                    int _rowNum = _startRowNum;
                    int _rowNumPenaltye = _startRowNum;
                    int _rowNumFreeze = _startRowNum;
                    int _colNum = 0;
                    int _colNumPenaltye = 0;
                    int _colNumFreeze = 0;
                    string _rowNumStr = _rowNum.ToString();
                    string _txtUpLvl = "";

                    //插入列(取最大)
                    _upLvllst = _lst.Where(q => q.wRecType == "D" && q.wDetailType == "LVLAGENT").ToList();
                    if (_upLvllst.Count > 0) {
                        upLvlcount = _upLvllst.GroupBy(p => new { p.wPenaltyRID }).Max(g => g.Count());
                    }
                    for (int i = 1; i <= upLvlcount * 2; i++) {
                        _ws.Columns.InsertCopy(12 + i, _ws.Columns["N"]);
                        if (i % 2 == 0) {
                            _txtUpLvl = Lang.txtLvlPenalty;
                        } else {
                            _txtUpLvl = Lang.txtLvlAgentCode_Old;
                        }
                        _ws.Cells[3, 12 + i].Value = _txtUpLvl;
                    }
                    //總數
                    decimal[] _LvlPenaltySum = new decimal[upLvlcount];
                    decimal _CompanyPenaltySum = 0;
                    decimal _RtnPenaltySum = 0;
                    decimal _RemainPenaltySum = 0;
                    decimal _FreezeAgentPenaltyAmtSum = 0;



                    foreach (var item in _lst) {
                        // Header
                        if (_penaltyRID != item.wPenaltyRID) {
                            if (item.wRecType == "H") {
                                _ws.Cells["A" + _rowNumStr].Value = item.wShareGrp; //線組
                                _ws.Cells["B" + _rowNumStr].Value = item.wAgentCode_Display;//戶口
                                _ws.Cells["C" + _rowNumStr].Value = item.wAgentCName;//戶口姓名
                                _ws.Cells["D" + _rowNumStr].Value = item.wRefNo;//單號碼
                                _ws.Cells["E" + _rowNumStr].Value = (item.wCreateDate == null) ? "" : ((DateTime)item.wCreateDate).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);//開單日期
                                _ws.Cells["F" + _rowNumStr].Value = item.wCreditDays;//天期
                                _ws.Cells["G" + _rowNumStr].Value = item.wIOUAmount10k;//金額(萬)
                                _ws.Cells["H" + _rowNumStr].Value = (item.wPenaltyStartDate == null) ? "" : ((DateTime)item.wPenaltyStartDate).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);//罰息日期
                                _ws.Cells["I" + _rowNumStr].Value = (item.wLvlPenaltyStartDate == null) ? "" : ((DateTime)item.wLvlPenaltyStartDate).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);//起始日(當月歸上線利息日)
                                _ws.Cells["J" + _rowNumStr].Value = item.wRemainAmt10k;//剩餘金額(萬)
                                _ws.Cells["K" + _rowNumStr].Value = item.wPassDays;//已簽天數
                                _ws.Cells["L" + _rowNumStr].Value = item.wPenaltyDays;//計息日數
                                _ws.Cells["M" + _rowNumStr].Value = item.wTotPenalty;//總利息
                            }

                            _upLvllst = _lst.Where(q => q.wRecType == "D" && q.wDetailType == "LVLAGENT" && q.wPenaltyRID == item.wPenaltyRID).ToList();
                            int col = 13;
                            foreach (var upLvlitem in _upLvllst) {
                                _ws.Cells[_rowNum - 1, col++].Value = upLvlitem.wLvlAgentCode_Old;//上線應收戶口
                                _ws.Cells[_rowNum - 1, col++].Value = upLvlitem.wLvlPenalty;//上線應收罰息
                                _LvlPenaltySum[(col - 15) / 2] = _LvlPenaltySum[(col - 15) / 2] + upLvlitem.wLvlPenalty ?? 0;

                            }
                            _colNum = 13 + upLvlcount * 2;
                            if (item.wRecType == "H") {
                                _ws.Cells[_rowNum - 1, _colNum++].Value = item.wCompanyPenalty;//公司應收罰息
                                _ws.Cells[_rowNum - 1, _colNum++].Value = item.wRtnPenalty;//已還罰息
                                _ws.Cells[_rowNum - 1, _colNum++].Value = item.wRemainPenalty;//未還罰息
                                _ws.Cells[_rowNum - 1, _colNum++].Value = item.wYearMth;//罰息期
                            }

                            _rowNumPenaltye = _rowNum;
                            _penaltyelst = _lst.Where(q => q.wRecType == "D" && q.wDetailType == "SETTLEINFO" && q.wPenaltyRID == item.wPenaltyRID).ToList();
                            foreach (var penaltyitem in _penaltyelst) {
                                _colNumPenaltye = _colNum;
                                _ws.Cells[_rowNumPenaltye - 1, _colNumPenaltye++].Value = (penaltyitem.wSettleDate == null) ? "" : ((DateTime)penaltyitem.wSettleDate).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);//歸還資料的日期  
                                _ws.Cells[_rowNumPenaltye - 1, _colNumPenaltye++].Value = penaltyitem.wSettleAmt;//歸還資料的金額  
                                _ws.Cells[_rowNumPenaltye - 1, _colNumPenaltye++].Value = penaltyitem.wRemark;//歸還資料的備註
                                _rowNumPenaltye++;
                            }
                            _colNum = _colNum + 3;
                            if (item.wRecType == "H") {
                                _ws.Cells[_rowNum - 1, _colNum++].Value = item.wDirectCredit_DiffPenaltyDay;//天期相差	
                                _ws.Cells[_rowNum - 1, _colNum++].Value = item.wDirectCredit_Penalty;//天期收益	
                                _ws.Cells[_rowNum - 1, _colNum++].Value = item.wDirectCredit_AgentCode_Display;//收益戶口	
                                _ws.Cells[_rowNum - 1, _colNum++].Value = item.wDirectCredit_CreditDays;//收益戶口簽碼天期	
                            }

                            _rowNumFreeze = _rowNum;
                            _freezelst = _lst.Where(q => q.wRecType == "D" && q.wDetailType == "FREEZE" && q.wPenaltyRID == item.wPenaltyRID).ToList();
                            foreach (var freezeitem in _freezelst) {
                                _colNumFreeze = _colNum;
                                _ws.Cells[_rowNumFreeze - 1, _colNumFreeze++].Value = freezeitem.wFreezeAgentCodeIn;//凍結戶口	
                                _ws.Cells[_rowNumFreeze - 1, _colNumFreeze++].Value = freezeitem.wFreezeAgentCName;//凍結戶口姓名	
                                _ws.Cells[_rowNumFreeze - 1, _colNumFreeze++].Value = (freezeitem.wFreezeStartDate == null) ? "" : ((DateTime)freezeitem.wFreezeStartDate).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);//凍結日期	
                                _ws.Cells[_rowNumFreeze - 1, _colNumFreeze++].Value = freezeitem.wFreezeAmt10k;//原凍結金額	
                                _ws.Cells[_rowNumFreeze - 1, _colNumFreeze++].Value = freezeitem.wFreezeSettleAmt10k;//歸還金額	
                                _ws.Cells[_rowNumFreeze - 1, _colNumFreeze++].Value = freezeitem.wFreezeRemainAmt10k;//剩餘凍結金額	
                                _ws.Cells[_rowNumFreeze - 1, _colNumFreeze++].Value = freezeitem.wFreezeRemainAmt10k;//凍結咭總數
                                _ws.Cells[_rowNumFreeze - 1, _colNumFreeze++].Value = freezeitem.wFreezeAgentPenaltyAmt;//當月利息歸凍結戶	
                                _ws.Cells[_rowNumFreeze - 1, _colNumFreeze++].Value = (freezeitem.wFreezeEndDate == null) ? "" : ((DateTime)freezeitem.wFreezeEndDate).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);//解凍日期	
                                _ws.Cells[_rowNumFreeze - 1, _colNumFreeze++].Value = (freezeitem.wFreezeCutOffDate == null) ? "" : ((DateTime)freezeitem.wFreezeCutOffDate).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);//截數日期(當月最後一日)	
                                _ws.Cells[_rowNumFreeze - 1, _colNumFreeze++].Value = freezeitem.wPenaltyRate;//息率	
                                _ws.Cells[_rowNumFreeze - 1, _colNumFreeze++].Value = freezeitem.wUnFreezeDays;//天數(解凍日期)	
                                _ws.Cells[_rowNumFreeze - 1, _colNumFreeze++].Value = freezeitem.wFreezeCutOffDays;//天數(截數日期)
                                _rowNumFreeze++;
                            }

                            _penaltyRID = item.wPenaltyRID;
                            _rowNum++;
                            _rowNum = MaxRowNum(_rowNum, _rowNumPenaltye, _rowNumFreeze);
                            _rowNumStr = _rowNum.ToString();
                        }

                    }


                    //填充顏色
                    FormatCell(_ws, _rowNum - 2, 0, 11, Color.FromArgb(226, 239, 218));
                    FormatCell(_ws, _rowNum - 2, 12, 16 + upLvlcount * 2, Color.FromArgb(204, 239, 255));
                    FormatCell(_ws, _rowNum - 2, 17 + upLvlcount * 2, 19 + upLvlcount * 2, Color.FromArgb(226, 239, 218));
                    FormatCell(_ws, _rowNum - 2, 20 + upLvlcount * 2, 23 + upLvlcount * 2, Color.FromArgb(255, 240, 225));
                    FormatCell(_ws, _rowNum - 2, 24 + upLvlcount * 2, 36 + upLvlcount * 2, Color.FromArgb(255, 255, 204));

                    CellRange crr = _ws.Rows[_rowNum - 1].Cells;
                    crr["A"].Value = Lang.txtSum + ":";
                    _ws.Cells[_rowNum - 1, 12].Formula = String.Format("=SUM(M{0}:M{1})", _startRowNum, _rowNum - 1);
                    _ws.Cells[_rowNum - 1, 12].Style.NumberFormat = "#,##0.0###;-#,##0.0###";


                    int k = 14;
                    for (k = 14; k < 13 + upLvlcount * 2; k += 2) {
                        _ws.Cells[_rowNum - 1, k].Value = _LvlPenaltySum[(k - 14) / 2];
                        _ws.Cells[_rowNum - 1, k].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                    }

                    _CompanyPenaltySum = _lst.Where(q => q.wRecType == "H").Sum(s => s.wCompanyPenalty ?? 0);
                    _ws.Cells[_rowNum - 1, k - 1].Value = _CompanyPenaltySum;
                    _ws.Cells[_rowNum - 1, k - 1].Style.NumberFormat = "#,##0.0###;-#,##0.0###";

                    _RtnPenaltySum = _lst.Where(q => q.wRecType == "H").Sum(s => s.wRtnPenalty ?? 0);
                    _ws.Cells[_rowNum - 1, k].Value = _RtnPenaltySum;
                    _ws.Cells[_rowNum - 1, k].Style.NumberFormat = "#,##0.0###;-#,##0.0###";

                    _RemainPenaltySum = _lst.Where(q => q.wRecType == "H").Sum(s => s.wRemainPenalty ?? 0);
                    _ws.Cells[_rowNum - 1, k + 1].Value = _RemainPenaltySum;
                    _ws.Cells[_rowNum - 1, k + 1].Style.NumberFormat = "#,##0.0###;-#,##0.0###";

                    _FreezeAgentPenaltyAmtSum = _lst.Where(q => q.wRecType == "D" && q.wDetailType == "FREEZE").Sum(s => s.wFreezeAgentPenaltyAmt ?? 0);
                    _ws.Cells[_rowNum - 1, k + 17].Value = _FreezeAgentPenaltyAmtSum;
                    _ws.Cells[_rowNum - 1, k + 17].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                    //總數加框
                    FormatLineCell(_ws, _rowNum - 1, 36 + upLvlcount * 2);

                    _excelSheet++;
                }
            } else {
                _ws = __excel.Worksheets[0];

                _ws.Cells["A1"].Value = __compGroupName;
                _ws.Cells["A1"].Value += "(" + (pPenaltyType == "F" ? Lang.global_txtForeign : (pPenaltyType == "IOU" ? Lang.global_txtSpecialIOULoan : Lang.txtOperating)) + ")" + Lang.typeRSPLITIOUPENALTYSTATUS_Report + " (" + ((pShowReturn == "N") ? Lang.txtMRemainderRecord : Lang.txtMReturnRecord) + ")";
                _ws.Cells["B2"].Value = (pAgentCode != "") ? (pAgentName + "(" + pAgentCode + ")") : Lang.global_txtAll;
                _ws.Cells["E2"].Value = (pShowSubLevel == "Y") ? Lang.txtUnderAgent : Lang.txtOwn;
                if (pYearMth.Length == 6) {
                    _ws.Cells["G2"].Value = Lang.wYearMth + ":";
                    _ws.Cells["H2"].Value = pYearMth;
                } else {
                    _ws.Cells["G2"].Value = Lang.global_txtDatePeriod + ":";
                    _ws.Cells["H2"].Value = _pFDate + Lang.global_txtTo + _pTDate;
                }
                _ws.Cells["AJ2"].Value = __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");

                int _startRowNum = 5;

                _ws.Cells["A" + _startRowNum.ToString()].Value = Lang.txtMsgNoRecord;
            }
            //*/
            return ExportExcelStream(__excel);

            // return __streamArr;
        }

        private int MaxRowNum(int _rowNum, int _rowNumPenaltye, int _rowNumFreeze) {
            int _maxRowNum = _rowNum;
            _maxRowNum = _rowNum < _rowNumPenaltye ? _rowNumPenaltye : _rowNum;
            _maxRowNum = _maxRowNum < _rowNumFreeze ? _rowNumFreeze : _maxRowNum;
            return _maxRowNum;
        }
        private void FormatCell(ExcelWorksheet ws, int currRow, int startCol, int currCol, Color _color) {
            for (int j = 4; j <= currRow; j++) {
                for (int i = startCol; i <= currCol; i++) {
                    ws.Rows[j].Cells[i].Style.FillPattern.SetSolid(_color);
                }
            }
        }
        private void FormatLineCell(ExcelWorksheet ws, int currRow, int currCol) {
            for (int i = 0; i <= currCol; i++) {
                ws.Rows[currRow].Cells[i].Style.Borders.SetBorders(MultipleBorders.Horizontal, Color.Black, LineStyle.Thin);
            }
        }
    }
}
