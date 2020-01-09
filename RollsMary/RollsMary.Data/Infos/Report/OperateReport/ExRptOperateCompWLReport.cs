using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Data;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 78. 營運系統-->股東上/下數報表 & 營運系統-->公司上/下數報表
    ///  Export78RptOperateCompWLReport
    /// </summary>
    public class ExRptOperateCompWLReport : BaseExcelReport, IExcelReport {

        public ExRptOperateCompWLReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            InitParam();
        }

        public byte[] ExportExcelReport() {
            DateTime? pFDate = null;
            DateTime? pTDate = null;
            string pShowType = "";
            string pCurrCodeType = "";
            int _sBase = 10000;
            Int64 pOperateCompRID = 0;
            pType = "COMP";
            if (__valCollect["pOperateCompRID"] is string) Int64.TryParse(__valCollect["pOperateCompRID"].ToString(), out pOperateCompRID);
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pShowType"] is string) pShowType = __valCollect["pShowType"].ToString();
            if (__valCollect["pShowType"] is string) pShowType = __valCollect["pShowType"].ToString();
            if (__valCollect["pCurrCodeType"] is string) pCurrCodeType = __valCollect["pCurrCodeType"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptOperateCompWinLossTemp.xlsx";
            ReportInfo _info = new ReportInfo();

            try {
                if (pCompNo == 0) {
                    pCompaniesStr = Lang.global_txtAll;
                } else {
                    pCompaniesStr = _info.GetCNameByGetMOperateCompList(pCompNo, null, null, null);
                }
                List<GetRptOperateWinLossCompResult> _compLst = _info.GetRptOperateWinLossCompTable(pCurrCodeType, pType, pOperateCompRID, pAgentCodeIn, pFDate, pTDate, pShowType);

                Dictionary<string, List<GetRptOperateWinLossCompResult>> _dict = GetRptDicitionaryByCurrCodeType(_compLst, pCurrCodeType);

                // _dict = _dict.OrderBy(x => x.Key).ToDictionary(x => x.Key, x => x.Value);

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];
                //營運系統-->公司上/下數報表 & 營運系統-->股東上/下數報表
                //營運系統-->公司上/下數報表 & 營運系統-->股東上/下數報表
                _tempWS.Cells["A1"].Value = __compGroupName + Lang.txtOperateCompWLReport;
                _tempWS.Cells["B2"].Value = pCompaniesStr;
                _tempWS.Cells["B3"].Value = Lang.txtFr + ((pFDate == null) ? "" : pFDate.Value.ToString(ConstantString.STR_DATE)) + Lang.global_txtTo + ((pTDate == null) ? "" : pTDate.Value.ToString(ConstantString.STR_DATE));
                _tempWS.Cells["G3"].Value = Lang.txtSettle + Lang.global_txtStatus + ": " + (pShowType == "O" ? Lang.global_txtSettleStatusOutstanding : Lang.txtSettleStatusSettled);
                _tempWS.Cells["Q3"].Value = Lang.txtPrintDate + ": " + __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _tempWS.Cells["K3"].Value = Lang.txtPrintLocation + ": " + __compMainName;

                _tempWS.Cells["O4"].Value = Lang.global_txtComp;

                int _startRow = 4;
                //if (_compLst != null && _compLst.Count() > 0) {
                foreach (KeyValuePair<string, List<GetRptOperateWinLossCompResult>> _itemLst in _dict) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    int _i = 0;
                    decimal wCompAmt = 0;
                    ExcelWorksheet _ws = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_itemLst.Key) ? "NIL" : _itemLst.Key, _tempWS);
                    //foreach (GetRptOperateWinLossCompResult item in _compLst) {
                    List<GetRptOperateWinLossCompResult> _lst = _itemLst.Value;

                    string _wCapitalCurrCode = _itemLst.Value.Where(r => !string.IsNullOrEmpty(r.wCapitalCurrCode)).Select(s => s.wCapitalCurrCode).FirstOrDefault();
                    string _wSettleCurrCode = _itemLst.Value.Where(r => !string.IsNullOrEmpty(r.wSettleCurrCode)).Select(s => s.wSettleCurrCode).FirstOrDefault();

                    if (pCurrCodeType == "C" && !string.IsNullOrEmpty(_wCapitalCurrCode)) {
                        _ws.Cells["A1"].Value = __compGroupName + Lang.txtOperateCompWLReport + "(" + _wCapitalCurrCode + ")";
                        _ws.Cells["O4"].Value = Lang.global_txtComp + "(" + _wCapitalCurrCode + ")";

                    } else if (pCurrCodeType == "S" && !string.IsNullOrEmpty(_wSettleCurrCode)) {
                        _ws.Cells["A1"].Value = __compGroupName + Lang.txtOperateCompWLReport + "(" + _wSettleCurrCode + ")";
                        _ws.Cells["O4"].Value = Lang.global_txtComp + "(" + _wSettleCurrCode + ")";
                    }

                    foreach (var item in _lst) {
                        _i++;
                        ////第一行 此行不用顯示 20170407
                        //if (item.wRptType.ToString() == "0") {   // Company Statistic Remark
                        //    _ws.Rows[_rowNum - 1].Height = 1000;
                        //    _ws.Cells.GetSubrange("A" + _rowNum.ToString(), "Q" + _rowNum.ToString()).Merged = true;
                        //    _ws.Cells["A" + _rowNum.ToString()].Style.FillPattern.SetSolid(Color.LightSkyBlue);
                        //    _ws.Cells["A" + _rowNum.ToString()].Style.VerticalAlignment = VerticalAlignmentStyle.Top;
                        //    _ws.Cells["A" + _rowNum.ToString()].Value = item.wCompStatisticRemark;
                        //    //公司匯總
                        //} else 
                        if (item.wRptType.ToString() == "B") {
                            if (_lst.Where(r => !string.IsNullOrEmpty(r.wRefNo) && r.wCompCName == item.wCompCName).Count() > 0) {
                                _ws.Cells.GetSubrange("A" + _rowNum.ToString(), "Q" + _rowNum.ToString()).Merged = true;
                                _ws.Cells["A" + _rowNumStr].Style.FillPattern.SetSolid(Color.LightGray);
                                _ws.Cells["A" + _rowNumStr].Value = item.wCompCName;
                            } else {
                                continue;
                            }

                        } else if (item.wRptType.ToString() == "D") {
                            _ws.Cells["A" + _rowNumStr].Value = (string.IsNullOrEmpty(item.wEndDate.ToString())) ? "" : Convert.ToDateTime(item.wEndDate).ToString(ConstantString.STR_DATE);
                            _ws.Cells["B" + _rowNumStr].Value = item.wRefNo;

                            //新增場次和局號 20170309
                            _ws.Cells["C" + _rowNumStr].Value = item.wSeqNo;
                            _ws.Cells["D" + _rowNumStr].Value = item.wSectionNo;

                            _ws.Cells["E" + _rowNumStr].Value = item.wCompCName ?? "";
                            _ws.Cells["F" + _rowNumStr].Value = item.wAgentCode_Display ?? "";
                            _ws.Cells["G" + _rowNumStr].Value = item.wAgentCName ?? "";
                            _ws.Cells["H" + _rowNumStr].Value = item.wGameSiteName;
                            _ws.Cells["I" + _rowNumStr].Value = item.wCapitalCurrCName;
                            if (Utils.StringToDecimal(item.wFxRate) != 0) {
                                _ws.Cells["J" + _rowNumStr].Value = Utils.StringToDecimal(item.wFxRate);
                            }

                            if (Utils.StringToDecimal(item.wCapital) != 0) {
                                _ws.Cells["K" + _rowNumStr].Value = Utils.StringToDecimal(item.wCapital) / _sBase;
                            }

                            //_ws.Cells["K" + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0"; 需要顯示小數 20170531

                            if (Utils.StringToDecimal(item.wRatio) != 0) {
                                _ws.Cells["L" + _rowNumStr].Value = Utils.StringToDecimal(item.wRatio);
                            }

                            _ws.Cells["L" + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";

                            if (Utils.StringToDecimal(item.wRolling) != 0) {
                                _ws.Cells["M" + _rowNumStr].Value = Utils.StringToDecimal(item.wRolling) / _sBase;
                            }
                            //  _ws.Cells["M" + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0"; 需要顯示小數 20170531
                            //_ws.Cells["L" + _rowNumStr].Value = (item.wWinLossHKD >= 0) ? Lang.txtUp : Lang.txtDown;

                            if (Utils.StringToDecimal(item.wWinLoss) != 0) {
                                _ws.Cells["N" + _rowNumStr].Value = Utils.StringToDecimal(item.wWinLoss) / _sBase;
                            }
                            _ws.Cells["N" + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";

                            if (Utils.StringToDecimal(item.wRealWinLossHKD_Final) != 0) {
                                _ws.Cells["O" + _rowNumStr].Value = Utils.StringToDecimal(item.wRealWinLossHKD_Final) / _sBase;
                            }
                            if (Utils.StringToDecimal(item.wCommissionDiffHKD) != 0) {
                                _ws.Cells["P" + _rowNumStr].Value = Utils.StringToDecimal(item.wCommissionDiffHKD) / _sBase;
                            }
                            if (Utils.StringToDecimal(item.wCommRate) != 0) {
                                _ws.Cells["Q" + _rowNumStr].Value = Utils.StringToDecimal(item.wCommRate);
                            }

                            //Excel裡面沒有wRemark??
                            _ws.Cells["R" + _rowNumStr].Value = item.wRemark ?? "";
                        } else if (item.wRptType.ToString() == "S") {
                            if (_lst.Where(r => !string.IsNullOrEmpty(r.wRefNo) && r.wCompCName == item.wCompCName).Count() > 0) {
                                _ws.Cells["N" + _rowNumStr].Value = Lang.txtSum;
                                if (Utils.StringToDecimal(item.wRealWinLossHKD_Final) != 0) {
                                    _ws.Cells["O" + _rowNumStr].Value = Utils.StringToDecimal(item.wRealWinLossHKD_Final) / _sBase;
                                }
                                if (Utils.StringToDecimal(item.wCommissionDiffHKD) != 0) {
                                    _ws.Cells["P" + _rowNumStr].Value = Utils.StringToDecimal(item.wCommissionDiffHKD) / _sBase;
                                }

                                //construct footer group by Company
                                char[] borderCells = "OP".ToCharArray();
                                foreach (var charV in borderCells) {
                                    _ws.Cells[charV + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                                    _ws.Cells[charV + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
                                    //_ws.Cells[charV + _rowNum.ToString()].Style.FillPattern.SetSolid(Color.LightGray);
                                    //_ws.Cells[charV + _rowNum.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                                }
                                _rowNum++;
                            } else {
                                continue;
                            }

                        } else if (item.wRptType.ToString() == "Z" && ((pCurrCodeType == "C" && !string.IsNullOrEmpty(item.wCapitalCurrCode)) || (pCurrCodeType == "S" && !string.IsNullOrEmpty(item.wSettleCurrCode)) || pCurrCodeType == "A")) {
                            _ws.Cells["N" + _rowNumStr].Value = Lang.txtSum;
                            if (Utils.StringToDecimal(item.wRealWinLossHKD_Final) != 0) {
                                _ws.Cells["O" + _rowNumStr].Value = Utils.StringToDecimal(item.wRealWinLossHKD_Final) / _sBase;
                            }
                            if (Utils.StringToDecimal(item.wCommissionDiffHKD) != 0) {
                                _ws.Cells["P" + _rowNumStr].Value = Utils.StringToDecimal(item.wCommissionDiffHKD) / _sBase;
                            }
                            char[] borderCells = "NOPQ".ToCharArray();
                            foreach (var charV in borderCells) {
                                _ws.Cells[charV + _rowNumStr].Style.FillPattern.SetSolid(Color.LightGreen);
                                _ws.Cells[charV + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            }
                        }
                        _ws.Cells["J" + _rowNumStr].Style.NumberFormat = _ws.Cells["N" + _rowNumStr].Style.NumberFormat = _ws.Cells["O" + _rowNumStr].Style.NumberFormat =
                        _ws.Cells["P" + _rowNumStr].Style.NumberFormat = _ws.Cells["Q" + _rowNumStr].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";


                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                    _ws.Columns[5].Delete();
                    _ws.Columns[5].Delete();
                    _ws.Columns[13].Delete();

                    #region draft

                    //_rowNum++;
                    //_startRow = _rowNum;
                    //var _Query = from w in _lst
                    //             group w by new {
                    //                 w.wOperateCompRID,
                    //                 w.wCompCName
                    //             } into g
                    //             select new {
                    //                 wOperateCompRID = g.Key.wOperateCompRID,
                    //                 wCompCName = g.Key.wCompCName,
                    //                 wRollingHKD = g.Sum(w => w.wRollingHKD),
                    //                 wCapitalHKD = g.Sum(w => w.wCapitalHKD),
                    //                 wWinLossUpDown = ((g.Sum(w => w.wWinLossHKD) >= 0) ? Lang.txtUp : Lang.txtDown),
                    //                 wWinLossHKD = g.Sum(w => w.wWinLossHKD),
                    //                 wRealWinLossFinalUpDown = ((g.Sum(w => w.wRealWinLossFinalHKD) >= 0) ? Lang.txtUp : Lang.txtDown),
                    //                 wRealWinLossFinalHKD = g.Sum(w => w.wRealWinLossFinalHKD),
                    //                 wGeniusUpDown = ((g.Sum(w => w.wGeniusAmtHKD) >= 0) ? Lang.txtUp : Lang.txtDown),
                    //                 wGeniusAmt = g.Sum(w => w.wGeniusAmtHKD)

                    //             };

                    //char[] _ANChars = "N".ToCharArray();

                    //_rowNumStr = _rowNum.ToString();
                    //_ws.Cells["L" + _rowNumStr].Value = Lang.txtCompName;
                    //_ws.Cells["N" + _rowNumStr].Value = Lang..wComp;

                    //_rowNum++;
                    //_startRow = _rowNum;
                    //decimal _wRealWinLossFinalHKDTotal = 0, _wGeniusAmtTotal = 0;
                    //foreach (var item in _Query.ToList()) {
                    //    _rowNumStr = _rowNum.ToString();

                    //    _ws.Cells["L" + _rowNumStr].Value = item.wCompCName;

                    //    _ws.Cells["M" + _rowNumStr].Value = item.wRealWinLossFinalUpDown;
                    //    _ws.Cells["N" + _rowNumStr].Value = Math.Abs((decimal)item.wRealWinLossFinalHKD);

                    //    //_ws.Cells["P" + _rowNumStr].Value = item.wGeniusUpDown;
                    //    //_ws.Cells["Q" + _rowNumStr].Value = Math.Abs((decimal)item.wGeniusAmt);
                    //    //_ws.Cells["L" + _rowNumStr].Value = Math.Abs((decimal)item.wRealWinLossFinalHKD/_sBase);

                    //    _wRealWinLossFinalHKDTotal += (decimal)item.wRealWinLossFinalHKD;
                    //    _wGeniusAmtTotal += (decimal)item.wGeniusAmt;
                    //    _rowNum++;
                    //}

                    //_endRow = _rowNum;
                    //if (_endRow > 0) {
                    //    _rowNum++;
                    //    CellRange crr = _ws.Rows[_endRow - 1].Cells;
                    //    crr["L.Value = Lang.txtSum + ":";
                    //    crr["L.Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    //    crr["M.Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    //    crr["N.Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);

                    //    _ws.Cells["M" + _endRow.ToString()].Value = (_wRealWinLossFinalHKDTotal >= 0 ? Lang.txtUp : Lang.txtDown);
                    //    _ws.Cells["N" + _endRow.ToString()].Value = Math.Abs(_wRealWinLossFinalHKDTotal);
                    //}

                    #endregion draft
                }


                if (_compLst.Where(r => r.wRptType == "D").Count() == 0) {
                    _tempWS.Cells["A" + (_startRow + 1).ToString()].Value = Lang.txtMsgNoRecord;
                } else {
                    __excel.Worksheets[0].Delete();
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.WriteEvtLog(ex.Message, ex);
            }

            return __streamArr;
        }


        private Dictionary<string, List<GetRptOperateWinLossCompResult>> GetRptDicitionaryByCurrCodeType(List<GetRptOperateWinLossCompResult> compLst, string pCurrCodeType) {
            Dictionary<string, List<GetRptOperateWinLossCompResult>> _dict = new Dictionary<string, List<GetRptOperateWinLossCompResult>>();

            if (compLst.Where(r => r.wRptType == "0").Count() == compLst.Count() || pCurrCodeType == "A") {
                foreach (GetRptOperateWinLossCompResult _rec in compLst) {
                    GetRptDictionaryByKey(_dict, _rec, "Sheet");
                }
            } else {
                #region 按貨幣分類
                if (pCurrCodeType == "C") {
                    List<string> _currCodeLis = compLst.Where(r => !string.IsNullOrEmpty(r.wCapitalCurrCName)).GroupBy(g => g.wCapitalCurrCName).Select(s => s.Key).ToList();
                    foreach (GetRptOperateWinLossCompResult _rec in compLst) {
                        GetRptDictionaryByKey(_dict, _rec, _rec.wCapitalCurrCName, _currCodeLis);
                    }

                } else if (pCurrCodeType == "S") {
                    List<string> _currCodeLis = compLst.Where(r => !string.IsNullOrEmpty(r.wSettleCurrCName)).GroupBy(g => g.wSettleCurrCName).Select(s => s.Key).ToList();
                    foreach (GetRptOperateWinLossCompResult _rec in compLst) {
                        GetRptDictionaryByKey(_dict, _rec, _rec.wSettleCurrCName, _currCodeLis);
                    }

                }
                #endregion

            }
            return _dict;

        }

        private Dictionary<string, List<GetRptOperateWinLossCompResult>> GetRptDictionaryByKey(Dictionary<string, List<GetRptOperateWinLossCompResult>> dict, GetRptOperateWinLossCompResult rec, string key, List<string> currCodeLis = null) {

            if (!string.IsNullOrEmpty(key)) {
                if (dict.ContainsKey(key)) {
                    dict[key].Add(rec);
                } else {
                    dict.Add(key, new List<GetRptOperateWinLossCompResult>() { rec });
                }
            } else {
                foreach (var item in currCodeLis) {
                    if (dict.ContainsKey(item)) {
                        dict[item].Add(rec);
                    } else {
                        dict.Add(item, new List<GetRptOperateWinLossCompResult>() { rec });
                    }
                }

            }

            return dict;
        }



    }
}