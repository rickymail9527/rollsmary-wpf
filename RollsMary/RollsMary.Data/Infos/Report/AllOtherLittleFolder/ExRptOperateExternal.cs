using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;

namespace RollsMary.Data.Infos.Report {
    /// <summary>
    /// 102.OperateExternal
    ///  Export102RptOperateExternal
    /// </summary>

    public class ExRptOperateExternal : BaseExcelReport, IExcelReport {

        public ExRptOperateExternal(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString()) ?? __localDateTimeNow;
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString()) ?? __localDateTimeNow;
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (!__isMacauTime) {
                pFDate = ((DateTime)pFDate).AddHours(-8).AddHours(__timeZoneDiff);
                ((DateTime)pFDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)pFDate)) ? 1 : 0);
                pTDate = ((DateTime)pTDate).AddHours(-8).AddHours(__timeZoneDiff);
                ((DateTime)pTDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)pTDate)) ? 1 : 0);
            }
            var rpt = new ReportInfo();
            try {
                if (pType == "DAY") {
                    //*wcf start
                    //the same day

                    List<GetRptOperateExternalResult> _expList = rpt.GetRptOperateExternalList(pFDate, pTDate.Value, pLineGrp);
                    List<GetRptOperateExternalResult> _grplst = _expList.GroupBy(p => new { p.wCurrCode }).OrderBy(p => p.Key.wCurrCode).Select(p => p.First()).ToList();
                    string _templatePath = __currDirectory + "ExcelTemplate\\RptOperateExternalReport.xlsx";// Server.MapPath("~/ExcelTemplate/RptOperateExternalReport.xlsx");
                    __excel = ExcelFile.Load(_templatePath);
                    ExcelWorksheet _tempWS = __excel.Worksheets[0];
                    _tempWS.Name = string.Format("{0}{1}{2}{3}{4}", pTDate.Value.Month, Lang.wMonth, pTDate.Value.Day, Lang.wDay, _tempWS.Name);
                    _tempWS.Cells["A2"].Value = string.Format("【{0}{1}{2}{3}{4}{5}】", pFDate.Value.Year, Lang.wYear, pFDate.Value.Month, Lang.wMonth, pFDate.Value.Day, Lang.wDay);
                    foreach (var _currCode in _grplst) {

                        ExcelWorksheet _ws = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_currCode.wCurrCode) ? "NIL" : _currCode.wCurrCode, _tempWS);
                        List<GetRptOperateExternalResult> _grpCurrLst = _expList.Where(w => w.wCurrCode == _currCode.wCurrCode).ToList();

                        if (_grpCurrLst.Count > 0) {
                            List<GetRptOperateExternalResult> _leftExpList = (from t in _grpCurrLst where t.wSumCustWinLoss >= 0 select t).ToList();
                            List<GetRptOperateExternalResult> _rightExpList = (from t in _grpCurrLst where t.wSumCustWinLoss < 0 select t).ToList();
                            int _leftTotal = _leftExpList.Count();
                            int _rightTotal = _rightExpList.Count();
                            int _max = (_leftTotal > _rightTotal) ? _leftTotal : _rightTotal;
                            int _startRow = 3;
                            int _currentRow = _startRow;
                            _ws.Rows[_startRow + 1].InsertCopy(_max - 1, _ws.Rows[_startRow]);

                            //total
                            CellRange crSum = _ws.Rows[5 + _max].Cells;
                            crSum["E"].Formula = string.Format("=SUM(E{0}:E{1})", _startRow + 1, _startRow + 1 + _max);
                            crSum["F"].Formula = string.Format("=SUM(F{0}:F{1})", _startRow + 1, _startRow + 1 + _max);
                            crSum["M"].Formula = string.Format("=SUM(M{0}:M{1})", _startRow + 1, _startRow + 1 + _max);
                            crSum["N"].Formula = string.Format("=SUM(N{0}:N{1})", _startRow + 1, _startRow + 1 + _max);

                            _ws.Cells["G" + (9 + _max).ToString()].Formula = string.Format("=ABS(-(E{0}+M{0}))", 6 + _max);
                            _ws.Cells["F" + (9 + _max).ToString()].Formula = _ws.Cells["F" + (9 + _max).ToString()].Formula.Replace("7", (6 + _max).ToString());//string.Format("=IF(-(E{0}+M{0})>=0,\"上\",\"下\")", 6 + _max);
                            _ws.Cells["J" + (9 + _max).ToString()].Formula = string.Format("=ABS(-(F{0}+N{0}))", 6 + _max);
                            //left
                            foreach (var item in _leftExpList) {
                                CellRange cr = _ws.Rows[_currentRow++].Cells;
                                cr["A"].Value = item.wCompCName; //場館
                                cr["B"].Value = item.wAgentCode_Display; //戶口
                                cr["C"].Value = item.wAgentCName; //戶名
                                cr["D"].Value = item.wRollingKey;  //本金
                                cr["E"].Value = item.wCustWinLoss;  //客上
                                cr["F"].Value = item.wRolling;  //轉碼
                                cr["G"].Value = item.wCapitalRemark;  //備註
                            }

                            //right
                            _currentRow = _startRow;
                            foreach (var item in _rightExpList) {
                                CellRange cr = _ws.Rows[_currentRow++].Cells;
                                cr["I"].Value = item.wCompCName; //場館
                                cr["J"].Value = item.wAgentCode_Display; //戶口
                                cr["K"].Value = item.wAgentCName; //戶名
                                cr["L"].Value = item.wRollingKey;  //本金
                                cr["M"].Value = item.wCustWinLoss;  //客上
                                cr["N"].Value = item.wRolling;  //轉碼
                                cr["O"].Value = item.wCapitalRemark;  //備註
                            }
                        }
                    }

                    if (_expList.Count == 0) {
                        int _tempStartRow = 4;
                        _tempWS.Cells["A" + _tempStartRow.ToString()].Value = Lang.txtMsgNoRecord;
                    } else {
                        __excel.Worksheets[0].Delete();
                    }

                } else if (pType == "WEEK") {
                    //Week
                    string _templatePath = __currDirectory + "ExcelTemplate/RptOperateExternalReportWeek.xlsx";// Server.MapPath("~/ExcelTemplate/RptOperateExternalReportWeek.xlsx");
                    __excel = ExcelFile.Load(_templatePath);
                    ExcelWorksheet _tempWS = __excel.Worksheets[0];
                    //_ws.Name = string.Format("{0}{1}{2}{3}{4}", pTDate.Value.Month, Lang.wMonth, pTDate.Value.Day,Lang.wDay, _ws.Name);
                    _tempWS.Cells["A2"].Value = string.Format("{0}({1}{2}{3}{4}~{5}{2}{6}{4})", Lang.txtRptOperateExternalReportWeek, pFDate.Value.Month, Lang.wMonth, pFDate.Value.Day, Lang.wDay, pTDate.Value.Month, pTDate.Value.Day);

                    List<GetRptOperateExternalResult> _weekList = rpt.GetRptOperateExternalList(pFDate, pTDate, pLineGrp);
                    List<GetRptOperateExternalResult> _grplst = _weekList.GroupBy(p => new { p.wCurrCode }).OrderBy(p => p.Key.wCurrCode).Select(p => p.First()).ToList();
                    foreach (var _currCode in _grplst) {
                        ExcelWorksheet _ws = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_currCode.wCurrCode) ? "NIL" : _currCode.wCurrCode, _tempWS);
                        List<GetRptOperateExternalResult> _grpCurrLst = _weekList.Where(w => w.wCurrCode == _currCode.wCurrCode).ToList();

                        if (_grpCurrLst.Count > 0) {
                            List<GetRptOperateExternalResult> _leftExpList = (from t in _grpCurrLst where t.wSumCustWinLoss >= 0 select t).ToList();
                            List<GetRptOperateExternalResult> _rightExpList = (from t in _grpCurrLst where t.wSumCustWinLoss < 0 select t).ToList();
                            int _leftTotal = _leftExpList.Count();
                            int _rightTotal = _rightExpList.Count();
                            int _leftAgentCnt = _leftExpList.Select(l => l.wAgentCodeIn).Distinct().Count();
                            int _rightAgentCnt = _rightExpList.Select(l => l.wAgentCodeIn).Distinct().Count();

                            //int _max = (_leftTotal > _rightTotal) ? _leftTotal : _rightTotal;
                            int _max = (_leftTotal + _leftAgentCnt - 1 > _rightTotal + _rightAgentCnt - 1) ? _leftTotal + _leftAgentCnt - 1 : _rightTotal + _rightAgentCnt - 1;
                            int _startRow = 4;
                            int _currentRow = _startRow;
                            _ws.Rows[_startRow + 1].InsertCopy(_max - 1, _ws.Rows[_startRow]);
                            decimal _totalRolling = 0;
                            decimal _totalCompWinLoss = 0;
                            CellRange cr_Head = null;
                            string _currAgentCodeIn = null;
                            decimal _currAgentWLSum = 0;

                            //left
                            foreach (var item in _leftExpList) {
                                CellRange cr = _ws.Rows[_currentRow++].Cells;
                                if (item.wAgentCodeIn != _currAgentCodeIn) {
                                    if (_currAgentCodeIn != null) cr = _ws.Rows[_currentRow++].Cells;
                                    cr_Head = cr;
                                    _currAgentCodeIn = item.wAgentCodeIn;
                                    _currAgentWLSum = 0;
                                    cr["A"].Value = item.wAgentCode_Display + " " + item.wAgentCName; //戶口及戶名
                                }
                                cr["B"].Value = item.wCompCName; //場館
                                cr["C"].Value = item.wRollingKey;  //本金
                                cr["D"].Value = item.wRolling;  //轉碼
                                cr["E"].Value = item.wCustWinLoss;  //客上下
                                _currAgentWLSum += item.wCustWinLoss;
                                _totalRolling += item.wRolling;
                                _totalCompWinLoss -= item.wCustWinLoss;
                                cr_Head["F"].Value = _currAgentWLSum >= 0 ? Lang.txtTotalRollingWin + _currAgentWLSum.ToString("#,##0.#") : Lang.txtTotalRollingLoss +
                                     Math.Abs(_currAgentWLSum).ToString("#,##0.#"); //總上水數
                                if (_currAgentWLSum < 0) cr_Head["M"].Style.Font.Color = Color.Red;
                            }

                            //right
                            cr_Head = null;
                            _currAgentCodeIn = null;
                            _currAgentWLSum = 0;
                            _currentRow = _startRow;
                            foreach (var item in _rightExpList) {
                                CellRange cr = _ws.Rows[_currentRow++].Cells;
                                if (item.wAgentCodeIn != _currAgentCodeIn) {
                                    if (_currAgentCodeIn != null) cr = _ws.Rows[_currentRow++].Cells;
                                    cr_Head = cr;
                                    _currAgentCodeIn = item.wAgentCodeIn;
                                    _currAgentWLSum = 0;
                                    cr["H"].Value = item.wAgentCode_Display + " " + item.wAgentCName; //戶口及戶名
                                }
                                cr["I"].Value = item.wCompCName; //場館
                                cr["J"].Value = item.wRollingKey;  //本金
                                cr["K"].Value = item.wRolling;  //轉碼
                                cr["L"].Value = item.wCustWinLoss;  //客上下
                                _currAgentWLSum += item.wCustWinLoss;
                                _totalRolling += item.wRolling;
                                _totalCompWinLoss -= item.wCustWinLoss;
                                cr_Head["M"].Value = _currAgentWLSum >= 0 ? Lang.txtTotalRollingWin + _currAgentWLSum.ToString("#,##0.#") :
                                    Lang.txtTotalRollingLoss + Math.Abs(_currAgentWLSum).ToString("#,##0.#"); //總下水數
                                if (_currAgentWLSum < 0) cr_Head["M"].Style.Font.Color = Color.Red;
                            }

                            //total
                            CellRange crSum = _ws.Rows[4 + _max].Cells;
                            crSum["C"].Formula = string.Format("=SUM(D{0}:D{1})", _startRow + 1, _startRow + 1 + _max); //總轉碼數
                            crSum["F"].Formula = string.Format("=SUM(E{0}:E{1})", _startRow + 1, _startRow + 1 + _max); //客人總上水數
                            crSum["J"].Formula = string.Format("=SUM(K{0}:K{1})", _startRow + 1, _startRow + 1 + _max); //總轉碼數
                            crSum["M"].Formula = string.Format("=SUM(L{0}:L{1})", _startRow + 1, _startRow + 1 + _max); //客人總下水數
                            string _compWL = _totalCompWinLoss >= 0 ? Lang.txtTotalRollingWin : Lang.txtTotalRollingLoss;
                            _ws.Cells["E" + (9 + _max).ToString()].Value = Lang.txtTotalRolling + (_totalRolling / 10000).ToString("#,##0.#") + Lang.txtHundredm + ", " +
                                Lang.wComp + _compWL + Math.Abs(_totalCompWinLoss).ToString("#,##0.#") + Lang.global_txtTenk;
                        }
                    }

                    if (_weekList.Count == 0) {
                        int _tempStartRow = 4;
                        _tempWS.Cells["A" + _tempStartRow.ToString()].Value = Lang.txtMsgNoRecord;
                    } else {
                        __excel.Worksheets[0].Delete();
                    }
                } else {
                    //Period == MONTH

                    string _templatePeriodPath = __currDirectory + "ExcelTemplate\\RptOperateExternalPeriodReport.xlsx";// Server.MapPath("~/ExcelTemplate/RptOperateExternalPeriodReport.xlsx");
                    __excel = ExcelFile.Load(_templatePeriodPath);
                    ExcelWorksheet _tempWS = __excel.Worksheets[0];
                    //get Sub title by from and to day
                    string _subTitle = string.Empty;
                    string _prefixTitle = string.Format("【{0}{1}{2}{3}{4}{5}", pFDate.Value.Year, Lang.wYear, pFDate.Value.Month, Lang.wMonth, pFDate.Value.Day, Lang.wDay);
                    if (pFDate.Value.Year == pTDate.Value.Year && pFDate.Value.Month == pTDate.Value.Month) {
                        _subTitle = string.Format("{0}~{1}{2}】", _prefixTitle, pTDate.Value.Day, Lang.wDay);
                    } else if (pFDate.Value.Year == pTDate.Value.Year) {
                        _subTitle = string.Format("{0}~{1}{2}{3}{4}】", _prefixTitle, pTDate.Value.Month, Lang.wMonth, pTDate.Value.Day, Lang.wDay);
                    } else {
                        _subTitle = string.Format("{0}~{1}{2}{3}{4}{5}{6}】", _prefixTitle, pTDate.Value.Year, Lang.wYear, pTDate.Value.Month, Lang.wMonth, pTDate.Value.Day, Lang.wDay);
                    }
                    _tempWS.Cells["B2"].Value = _subTitle;

                    List<GetRptOperateExternalPeriodResult> _periodList = rpt.GetRptOperateExternalPeriodList(pFDate, pTDate, pLineGrp);
                    List<GetRptOperateExternalPeriodResult> _grplst = _periodList.GroupBy(p => new { p.wCurrCode }).OrderBy(p => p.Key.wCurrCode).Select(p => p.First()).ToList();
                    foreach (var _currCode in _grplst) {
                        ExcelWorksheet _ws = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_currCode.wCurrCode) ? "NIL" : _currCode.wCurrCode, _tempWS);
                        List<GetRptOperateExternalPeriodResult> _grpCurrLst = _periodList.Where(w => w.wCurrCode == _currCode.wCurrCode).ToList();

                        if (_periodList.Count() > 0) {
                            List<GetRptOperateExternalPeriodResult> _leftExpList = (from t in _grpCurrLst where t.wOpExtCustWinLoss >= 0 select t).ToList();
                            List<GetRptOperateExternalPeriodResult> _rightExpList = (from t in _grpCurrLst where t.wOpExtCustWinLoss < 0 select t).ToList();
                            int _leftTotal = _leftExpList.Count();
                            int _rightTotal = _rightExpList.Count();
                            int _max = (_leftTotal > _rightTotal) ? _leftTotal : _rightTotal;
                            int _startRow = 3;
                            int _currentRow = _startRow;
                            _ws.Rows[_startRow + 1].InsertCopy(_max - 1, _ws.Rows[_startRow]);

                            //total
                            CellRange crSum = _ws.Rows[6 + _max].Cells;
                            crSum["E"].Formula = string.Format("=SUM(E{0}:E{1})", _startRow + 1, _startRow + 1 + _max);
                            crSum["F"].Formula = string.Format("=SUM(F{0}:F{1})", _startRow + 1, _startRow + 1 + _max);
                            crSum["G"].Formula = string.Format("=SUM(G{0}:G{1})", _startRow + 1, _startRow + 1 + _max);

                            crSum["R"].Formula = string.Format("=SUM(R{0}:R{1})", _startRow + 1, _startRow + 1 + _max);
                            crSum["S"].Formula = string.Format("=SUM(S{0}:S{1})", _startRow + 1, _startRow + 1 + _max);
                            crSum["T"].Formula = string.Format("=SUM(T{0}:T{1})", _startRow + 1, _startRow + 1 + _max);
                            string _formula = _ws.Cells["G" + (_max + 11).ToString()].Formula;
                            _formula = _formula.Replace("8", (_max + 7).ToString());
                            _ws.Cells["G" + (_max + 11).ToString()].Formula = _formula;
                            //left
                            foreach (var item in _leftExpList) {
                                CellRange cr = _ws.Rows[_currentRow++].Cells;
                                cr["A"].Value = _currentRow - 3;   //序號
                                cr["B"].Value = item.wAgentCode_Display;  //戶口
                                cr["C"].Value = item.wAgentCName;  //戶名
                                cr["E"].Value = item.wOpExtCustWinLoss;  //客人私營上水數
                                cr["F"].Value = item.wOpExtRolling; //私營轉碼
                                cr["G"].Value = item.wOpExtRollCnt; //私營場次
                                cr["H"].Formula = string.Format("=E{0}/F{0}*(-1)", _currentRow); //殺數比例
                                cr["I"].Value = item.wCustWinLoss; //客人面上落數
                                cr["J"].Value = item.wRolling; //面轉碼
                                cr["K"].Value = item.wRollCnt;  //面場次
                                cr["L"].Formula = string.Format("=F{0}/J{0}", _currentRow);  //轉碼(對比)	=F4/J4
                                cr["M"].Formula = string.Format("=G{0}/K{0}", _currentRow); //場次(對比)  =G4/K4
                            }

                            //RIGHT
                            _currentRow = 3;
                            foreach (var item in _rightExpList) {
                                CellRange cr = _ws.Rows[_currentRow++].Cells;
                                cr["O"].Value = _currentRow - 3;   //序號
                                cr["P"].Value = item.wAgentCode_Display;  //戶口
                                cr["Q"].Value = item.wAgentCName;  //戶名
                                cr["R"].Value = item.wOpExtCustWinLoss;  //客人私營上水數
                                cr["S"].Value = item.wOpExtRolling; //私營轉碼
                                cr["T"].Value = item.wOpExtRollCnt; //私營場次
                                cr["U"].Formula = string.Format("=R{0}/S{0}*(-1)", _currentRow); ; //殺數比例	 =R4/S4*(-1)
                                cr["V"].Value = item.wCustWinLoss; //客人面上落數
                                cr["W"].Value = item.wRolling; //面轉碼
                                cr["X"].Value = item.wRollCnt;  //面場次
                                cr["Y"].Formula = string.Format("=S{0}/W{0}", _currentRow); ; //轉碼(對比)	 =S4/W4
                                cr["Z"].Formula = string.Format("=T{0}/X{0}", _currentRow); ;//場次(對比)  =T4/X4
                            }
                        }
                    }

                    if (_periodList.Count == 0) {
                        int _tempStartRow = 4;
                        _tempWS.Cells["A" + _tempStartRow.ToString()].Value = Lang.txtMsgNoRecord;
                    } else {
                        __excel.Worksheets[0].Delete();
                    }
                    //end wcf*/
                }
                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;
        }
    }
}