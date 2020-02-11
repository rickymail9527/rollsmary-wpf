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
            string pIsShowRtn = "N";
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentName = __valCollect["pAgentCName"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pCutOffDate"] is string) pCutOffDate = Utils.StringToDateTime(__valCollect["pCutOffDate"].ToString());
            if (__valCollect["pShowPenaltyOpt"] is string) pShowPenaltyOpt = __valCollect["pShowPenaltyOpt"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pShowLineGrp"] is string) pShowLineGrp = __valCollect["pShowLineGrp"].ToString();
            if (__valCollect["pPenaltyType"] is string) pPenaltyType = __valCollect["pPenaltyType"].ToString();
            if (__valCollect["pShowSubLevel"] is string) pShowSubLevel = __valCollect["pShowSubLevel"].ToString();
            if (__valCollect["pIsShowRtn"] is string) pIsShowRtn = __valCollect["pIsShowRtn"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();
            if (__valCollect["pPreviewSettle"] is string) pPreviewSettle = __valCollect["pPreviewSettle"].ToString();



            string _templatePath = __currDirectory + "ExcelTemplate\\RptSplitIOUPenaltyStatus.xlsx";
            //wcf start
            var rpt = new ReportInfo();
            List<GetRptSplitIOUPenaltyStatusResult> _tmplst = new List<GetRptSplitIOUPenaltyStatusResult>();
            List<GetRptSplitIOUPenaltyStatusResult> _lst = new List<GetRptSplitIOUPenaltyStatusResult>();
            List<GetRptSplitIOUPenaltyStatusResult> _upLvllst = new List<GetRptSplitIOUPenaltyStatusResult>();
            List<GetRptLookUpResult> _countryName = rpt.GetRptLookUpList("", "COUNTRY", "", "");

            string _year = "";
            string _month = "";
            if (pYearMth.Length == 6) {
                _year = pYearMth.Substring(0, 4);
                _month = pYearMth.Substring(4, 2);
            }
            string _pFDate = (pFDate == null) ? "" : ((DateTime)pFDate).ToString("yyyy-MM-dd");
            string _pTDate = (pTDate == null) ? "" : ((DateTime)pTDate).ToString("yyyy-MM-dd");
            _tmplst = rpt.GetRptSplitIOUPenaltyStatus(pAgentCodeIn, _year, _month, pFDate, pTDate, pCutOffDate, pShowPenaltyOpt, pLineGrp, pShowLineGrp, pPenaltyType, pShowSubLevel, pIsShowRtn, pIncludeInactiveAccount, pPreviewSettle);
            int _excelSheet = 0;
            __excel = ExcelFile.Load(_templatePath);
            ExcelWorksheet _ws = __excel.Worksheets[_excelSheet];
            if (_tmplst.Count > 0) {
                var _groupBySheetLst = _tmplst.Where(s => s.wRecType == "H").GroupBy(p => new { p.wCompLocation, p.wCurrCode }).Select(g => g.First()).ToList();
                foreach (var _groupBySheet in _groupBySheetLst) {
                    _ws = __excel.Worksheets[0];
                    string _sheetName = _countryName.Where(q => q.wCode == _groupBySheet.wCompLocation).FirstOrDefault().wTitle + " - " + _groupBySheet.wCurrCode;

                    if (_excelSheet > 0) {
                        _ws = __excel.Worksheets.AddCopy(_sheetName, _ws);
                    } else {
                        _ws.Name = _sheetName;
                    }
                    _excelSheet++;
                }

                _excelSheet = 0;

                foreach (var _groupBySheet in _groupBySheetLst) {
                    _ws = __excel.Worksheets[_excelSheet];
                    _lst = (from e in _tmplst
                            where e.wCompLocation == _groupBySheet.wCompLocation && e.wCurrCode == _groupBySheet.wCurrCode
                            orderby e.wAgentCode_Display, e.wRefNo, e.wYearMth, e.wPenaltyRID, e.wRecType descending, e.wDetailType
                            select e).ToList();

                    _ws.Cells["A1"].Value = __compGroupName;
                    _ws.Cells["A1"].Value += "(" + (pPenaltyType == "F" ? Lang.global_txtForeign : (pPenaltyType == "IOU" ? Lang.global_txtSpecialIOULoan : Lang.txtOperating)) + ")" + Lang.typeRSPLITIOUPENALTYSTATUS_Report + " (" + ((pShowReturn == "N") ? Lang.txtMRemainderRecord : Lang.txtMReturnRecord) + ")";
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
                    _ws.Cells["L2"].Value = _groupBySheet.wCurrCode;
                    _ws.Cells["AJ2"].Value = __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ") + " (" + __compMainName + ")";


                    int _startRowNum = 4;
                    long? _penaltyRID = null;

                    int upLvlcount = 0;
                    int _rowNum = _startRowNum;
                    int _colNum = 0;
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

                    Dictionary<int, decimal> _upLvlPenaltyList = new Dictionary<int, decimal>();

                    int _upLvlColNum = 13;//上線應收戶口開始的列
                    int _settleInfoRowNum = _rowNum;//歸還資料開始的行
                    int _settleInfoColNum = _upLvlColNum + upLvlcount * 2 + 5;//歸還資料開始的列
                    int _freezeRowNum = _rowNum;//凍結資料開始的行
                    int _freezeColNum = _upLvlColNum + upLvlcount * 2 + 12;//凍結資料開始的列

                    foreach (var item in _lst) {
                        // Header
                        if (_penaltyRID != item.wPenaltyRID) {
                            if (_penaltyRID != null) {
                                if (_rowNum == _settleInfoRowNum && _rowNum == _freezeRowNum) {
                                    _rowNum++;
                                } else {
                                    _rowNum = _settleInfoRowNum > _freezeRowNum ? _settleInfoRowNum : _freezeRowNum;//取歸還資料和凍結折算明細比較大的RowNum作為下個wPenaltyRID的開始
                                }
                            }
                            _penaltyRID = item.wPenaltyRID;

                            _upLvlColNum = 13;
                            _settleInfoRowNum = _rowNum;
                            _freezeRowNum = _rowNum;
                            _colNum = 0;
                            if (item.wRecType == "H") {
                                _ws.Cells[_rowNum, _colNum++].Value = item.wShareGrp; //線組
                                _ws.Cells[_rowNum, _colNum++].Value = item.wAgentCode_Display;//戶口
                                _ws.Cells[_rowNum, _colNum++].Value = item.wAgentCName;//戶口姓名
                                _ws.Cells[_rowNum, _colNum++].Value = item.wRefNo;//單號碼
                                _ws.Cells[_rowNum, _colNum++].Value = (item.wCreateDate == null) ? "" : ((DateTime)item.wCreateDate).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);//開單日期
                                _ws.Cells[_rowNum, _colNum++].Value = item.wCreditDays;//天期
                                _ws.Cells[_rowNum, _colNum++].Value = item.wPenaltyRate;//息率	
                                _ws.Cells[_rowNum, _colNum++].Value = item.wIOUAmount10k;//金額(萬)
                                _ws.Cells[_rowNum, _colNum++].Value = (item.wPenaltyStartDate == null) ? "" : ((DateTime)item.wPenaltyStartDate).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);//罰息日期
                                _ws.Cells[_rowNum, _colNum++].Value = (item.wLvlPenaltyEndDateNextDate == null) ? "" : ((DateTime)item.wLvlPenaltyEndDateNextDate).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);//起始日(扣除天期差日期)
                                _ws.Cells[_rowNum, _colNum++].Value = item.wRemainAmt10k;//剩餘金額(萬)
                                _ws.Cells[_rowNum, _colNum++].Value = item.wPenaltyDays;//計息日數
                                _ws.Cells[_rowNum, _colNum++].Value = item.wTotPenalty;//總利息

                                _colNum = _colNum + upLvlcount * 2;//跳過上線應收戶口和上線應收罰息

                                _ws.Cells[_rowNum, _colNum++].Value = item.wCompanyPenalty;//公司應收罰息
                                _ws.Cells[_rowNum, _colNum++].Value = item.wRtnPenalty;//已還罰息
                                _ws.Cells[_rowNum, _colNum++].Value = item.wCurMthRtnPenalty;//本月已還罰息
                                _ws.Cells[_rowNum, _colNum++].Value = item.wRemainPenalty;//未還罰息
                                _ws.Cells[_rowNum, _colNum++].Value = item.wYearMth;//罰息期

                                _colNum = _colNum + 3;//跳過歸還資料

                                _ws.Cells[_rowNum, _colNum++].Value = item.wDirectCredit_DiffPenaltyDay;//天期相差	
                                _ws.Cells[_rowNum, _colNum++].Value = item.wDirectCredit_Penalty;//天期收益	
                                _ws.Cells[_rowNum, _colNum++].Value = item.wDirectCredit_AgentCode_Display;//收益戶口	
                                _ws.Cells[_rowNum, _colNum++].Value = item.wDirectCredit_CreditDays;//收益戶口簽碼天期
                            }

                        } else {
                            if (item.wRecType == "D" && item.wDetailType == "LVLAGENT") {
                                _ws.Cells[_rowNum, _upLvlColNum++].Value = item.wLvlAgentCode_Old;//上線應收戶口

                                if (!_upLvlPenaltyList.Keys.Contains(_upLvlColNum)) {//為了統計上線戶口的沒一列的罰息
                                    _upLvlPenaltyList.Add(_upLvlColNum, item.wLvlPenalty ?? 0);
                                } else {
                                    _upLvlPenaltyList[_upLvlColNum] += item.wLvlPenalty ?? 0;
                                }

                                _ws.Cells[_rowNum, _upLvlColNum++].Value = item.wLvlPenalty;//上線應收罰息

                            }

                            if (item.wRecType == "D" && item.wDetailType == "SETTLEINFO") {
                                _ws.Cells[_settleInfoRowNum, 0].Value = item.wShareGrp; //線組
                                _ws.Cells[_settleInfoRowNum, 1].Value = item.wAgentCode_Display;//戶口
                                _ws.Cells[_settleInfoRowNum, 2].Value = item.wAgentCName;//戶口姓名
                                _ws.Cells[_settleInfoRowNum, 3].Value = item.wRefNo;//單號碼

                                _ws.Cells[_settleInfoRowNum, _settleInfoColNum].Value = (item.wSettleDate == null) ? "" : ((DateTime)item.wSettleDate).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);//歸還資料的日期  
                                _ws.Cells[_settleInfoRowNum, _settleInfoColNum + 1].Value = item.wSettleAmt;//歸還資料的金額  
                                _ws.Cells[_settleInfoRowNum, _settleInfoColNum + 2].Value = item.wRemark;//歸還資料的備註
                                _settleInfoRowNum++;
                            }

                            if (item.wRecType == "D" && item.wDetailType == "FREEZE") {
                                _ws.Cells[_freezeRowNum, 0].Value = item.wShareGrp; //線組
                                _ws.Cells[_freezeRowNum, 1].Value = item.wAgentCode_Display;//戶口
                                _ws.Cells[_freezeRowNum, 2].Value = item.wAgentCName;//戶口姓名
                                _ws.Cells[_freezeRowNum, 3].Value = item.wRefNo;//單號碼

                                _ws.Cells[_freezeRowNum, _freezeColNum].Value = item.wFreezeAgentCode_Display;//凍結戶口	
                                _ws.Cells[_freezeRowNum, _freezeColNum + 1].Value = item.wFreezeAgentCName;//凍結戶口姓名	
                                _ws.Cells[_freezeRowNum, _freezeColNum + 2].Value = (item.wFreezeStartDate == null) ? "" : ((DateTime)item.wFreezeStartDate).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);//凍結日期	
                                _ws.Cells[_freezeRowNum, _freezeColNum + 3].Value = item.wFreezeAmt10k;//原凍結金額	
                                _ws.Cells[_freezeRowNum, _freezeColNum + 4].Value = item.wFreezeSettleAmt10k;//歸還金額	
                                _ws.Cells[_freezeRowNum, _freezeColNum + 5].Value = item.wFreezeRemainAmt10k;//剩餘凍結金額	
                                _ws.Cells[_freezeRowNum, _freezeColNum + 6].Value = item.wFreezeRemainAmt10k;//凍結咭總數
                                _ws.Cells[_freezeRowNum, _freezeColNum + 7].Value = item.wFreezeAgentPenaltyAmt;//當月利息歸凍結戶	
                                _ws.Cells[_freezeRowNum, _freezeColNum + 8].Value = (item.wFreezeEndDate == null) ? "" : ((DateTime)item.wFreezeEndDate).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);//解凍日期	
                                _ws.Cells[_freezeRowNum, _freezeColNum + 9].Value = (item.wFreezeCutOffDate == null) ? "" : ((DateTime)item.wFreezeCutOffDate).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);//截數日期(當月最後一日)	
                                _ws.Cells[_freezeRowNum, _freezeColNum + 10].Value = item.wUnFreezeDays;//天數(解凍日期)	
                                _ws.Cells[_freezeRowNum, _freezeColNum + 11].Value = item.wFreezeCutOffDays;//天數(截數日期)
                                _freezeRowNum++;
                            }
                        }
                    }

                    if (_penaltyRID != null) {
                        if (_rowNum == _settleInfoRowNum && _rowNum == _freezeRowNum) {
                            _rowNum++;
                        } else {
                            _rowNum = _settleInfoRowNum > _freezeRowNum ? _settleInfoRowNum : _freezeRowNum;//因為最尾不是Header，所以要加最尾的Detail
                        }
                    }

                    //填充顏色
                    FormatCell(_ws, _rowNum - 1, 0, 11, Color.FromArgb(226, 239, 218));
                    FormatCell(_ws, _rowNum - 1, 12, 17 + upLvlcount * 2, Color.FromArgb(204, 239, 255));
                    FormatCell(_ws, _rowNum - 1, 18 + upLvlcount * 2, 20 + upLvlcount * 2, Color.FromArgb(226, 239, 218));
                    FormatCell(_ws, _rowNum - 1, 21 + upLvlcount * 2, 24 + upLvlcount * 2, Color.FromArgb(255, 240, 225));
                    FormatCell(_ws, _rowNum - 1, 25 + upLvlcount * 2, 36 + upLvlcount * 2, Color.FromArgb(255, 255, 204));

                    //總和
                    _ws.Cells[_rowNum, 0].Value = Lang.txtSum + ":";

                    _ws.Cells[_rowNum, 12].Value = _lst.Where(q => q.wRecType == "H").Sum(s => s.wTotPenalty ?? 0);//總利息總和
                    _ws.Cells[_rowNum, 12].Style.NumberFormat = "#,##0.0###;-#,##0.0###";


                    int k = 14;
                    for (k = 14; k < 13 + upLvlcount * 2; k += 2) {//上線罰息總和
                        _ws.Cells[_rowNum, k].Value = _upLvlPenaltyList[k];
                        _ws.Cells[_rowNum, k].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                    }

                    _ws.Cells[_rowNum, k - 1].Value = _lst.Where(q => q.wRecType == "H").Sum(s => s.wCompanyPenalty ?? 0);//公司應收罰息總和
                    _ws.Cells[_rowNum, k - 1].Style.NumberFormat = "#,##0.0###;-#,##0.0###";

                    _ws.Cells[_rowNum, k].Value = _lst.Where(q => q.wRecType == "H").Sum(s => s.wRtnPenalty ?? 0);//已還罰息總和
                    _ws.Cells[_rowNum, k].Style.NumberFormat = "#,##0.0###;-#,##0.0###";

                    _ws.Cells[_rowNum, k + 1].Value = _lst.Where(q => q.wRecType == "H").Sum(s => s.wCurMthRtnPenalty ?? 0);//本月已還罰息總和
                    _ws.Cells[_rowNum, k + 1].Style.NumberFormat = "#,##0.0###;-#,##0.0###";

                    _ws.Cells[_rowNum, k + 2].Value = _lst.Where(q => q.wRecType == "H").Sum(s => s.wRemainPenalty ?? 0);//未還罰息總和
                    _ws.Cells[_rowNum, k + 2].Style.NumberFormat = "#,##0.0###;-#,##0.0###";

                    _ws.Cells[_rowNum, k + 18].Value = _lst.Where(q => q.wRecType == "D" && q.wDetailType == "FREEZE").Sum(s => s.wFreezeAgentPenaltyAmt ?? 0);//當月利息歸凍結戶總和
                    _ws.Cells[_rowNum, k + 18].Style.NumberFormat = "#,##0.0###;-#,##0.0###";

                    //總數加框
                    FormatLineCell(_ws, _rowNum, 36 + upLvlcount * 2);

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

            return ExportExcelStream(__excel);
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
