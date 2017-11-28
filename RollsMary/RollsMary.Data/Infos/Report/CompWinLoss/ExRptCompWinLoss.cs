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
    ///  凍M歸還報表
    ///  Export44RptIOUPenaltySettle
    /// </summary>
    public class ExRptCompWinLoss : BaseExcelReport, IExcelReport {

        public ExRptCompWinLoss(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            decimal baseAmt = 10000;
            string pAgentName = "";
            string pLocation = "";
            string pLocationName = "";
            if (__valCollect["pCompanies"] is string) int.TryParse(__valCollect["pCompanies"].ToString(), out pCompNo);
            //if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            //if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            //if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            //if (__valCollect["pAgentID"] is string) pAgentCode = __valCollect["pAgentID"].ToString();
            //if (__valCollect["pMType"] is string) pMType = __valCollect["pMType"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pCurrCode"] is string) pCurrCode = __valCollect["pCurrCode"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptCompWinLoss.xlsx"; //Server.MapPath("~/ExcelTemplate/RptIOUPenaltySettle.xlsx");

            try {
                //wcf start
                var rpt = new ReportInfo();
                List<GetRptCompWinLossTranResult> _allLst = rpt.GetRptCompWinLossTran(pLocation, pCompNo, pCageCodeIn, pYearMth, pCurrCode);
                List<GetRptCompWinLossTran_RollingResult> _allRollingLst = rpt.GetRptCompWinLossTran_Rolling(pLocation, pCompNo, pYearMth, pCurrCode);

                SortedDictionary<int, List<GetRptCompWinLossTranResult>> _dict = new SortedDictionary<int, List<GetRptCompWinLossTranResult>>();

                if (_allLst.Count() > 0) {
                    foreach (GetRptCompWinLossTranResult _rec in _allLst) {
                        //if (!__isMacauTime && _rec.wCurDateTime != null) {
                        //    _rec.wCurDateTime = ((DateTime)_rec.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                        //    ((DateTime)_rec.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCurDateTime)) ? 1 : 0);
                        //}

                        if (_dict.ContainsKey(_rec.wSortSeq)) {
                            _dict[_rec.wSortSeq].Add(_rec);
                        } else {
                            _dict.Add(_rec.wSortSeq, new List<GetRptCompWinLossTranResult>() { _rec });
                        }
                    }
                    //if (!__isMacauTime) {
                    //    pFDate = ((DateTime)pFDate).AddHours(-8).AddHours(__timeZoneDiff);
                    //    ((DateTime)pFDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)pFDate)) ? 1 : 0);
                    //    pTDate = ((DateTime)pTDate).AddHours(-8).AddHours(__timeZoneDiff);
                    //    ((DateTime)pTDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)pTDate)) ? 1 : 0);
                    //}
                }

                if (pCompNo == 0)
                    pCompaniesStr = Lang.typeCompAll;
                //else if (__wcf.GetMCompany().Where(q => (q.wCompNo == pCompNo) && q.wStatus == "A" && (pLocation == "" || q.wLocation == pLocation)).Any())
                //    pCompaniesStr = string.Join(",", __wcf.GetMCompany().Where(q => (q.wCompNo == pCompNo) && (pLocation == "" || q.wLocation == pLocation)).Select(q => q.wCName).ToArray<string>());
                else {
                    pCompaniesStr = rpt.GetRptFnCompaniesStr(pLocation, String.Empty, pCompNo);
                }

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];
                //凍M歸還報表
                _tempWS.Cells["B1"].Value = Lang.typeRCOMPWINLOSSRPT_Report + " " + pCurrCode;
                _tempWS.Cells["B2"].Value = pLocationName;
                //_tempWS.Cells["F2"].Value = __wcf.GetCurrCode(pLocation);
                _tempWS.Cells["B3"].Value = pCompaniesStr;
                _tempWS.Cells["B4"].Value = pYearMth;
                _tempWS.Cells["H2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _tempWS.Cells["H3"].Value = __compMainName;

                int _tempStartRowNum = 7;
                //long? _penaltyRID = null;
                foreach (KeyValuePair<int, List<GetRptCompWinLossTranResult>> _itemLst in _dict) {
                    ExcelWorksheet _ws = __excel.Worksheets.AddCopy(_itemLst.Value.FirstOrDefault().wCompCName, _tempWS);
                    _ws.Cells["A6"].Value = _itemLst.Value.FirstOrDefault().wCompCName + Lang.txt_DailyCompWinLossReport;
                    int itemCompNo = _itemLst.Value.FirstOrDefault().wCompNo;
                    int _startRowNum = _tempStartRowNum;
                    int _rowNum = _startRowNum;
                    string _rowNumStr = _rowNum.ToString();

                    List<int> _subSumRowList = new List<int>();
                    char[] _ALChars = "".ToCharArray();
                    char[] _ALCharsM = "BCDEGH".ToCharArray();
                    //char[] _ALCharsSum = "".ToCharArray();
                    char[] _ALCharsT = "A".ToCharArray();

                    decimal mthWinLossAmt = decimal.Zero;
                    decimal mthBuyChipAmt = decimal.Zero;
                    decimal mthRollingAmt = decimal.Zero;
                    decimal mthCasinoWinLossAmt = decimal.Zero;

                    List<GetRptCompWinLossTranResult> _lst = _itemLst.Value;
                    Dictionary<DateTime, List<GetRptCompWinLossTranResult>> _dateDict = new Dictionary<DateTime, List<GetRptCompWinLossTranResult>>();
                    List<string> compWinLossCurrLst = new List<string>();
                    List<string> compWinLossCurrChipLst = new List<string>();
                    List<string> rollingCurrChipLst = new List<string>();
                    List<string> rollingChipLst = new List<string>();
                    List<string> winLossCompLst = new List<string>();
                    List<string> winLossCurrChipCompLst = new List<string>();
                    List<string> buyChipCurrChipCompLst = new List<string>();
                    Dictionary<string, List<string>> allCurrChipCompDict = new Dictionary<string, List<string>>();

                    foreach (GetRptCompWinLossTranResult _rec in _lst) {
                        if (_dateDict.ContainsKey(_rec.wDate)) {
                            _dateDict[_rec.wDate].Add(_rec);
                        } else {
                            _dateDict.Add(_rec.wDate, new List<GetRptCompWinLossTranResult>() { _rec });
                        }
                        if (!compWinLossCurrLst.Contains(_rec.wCurrCode))
                            compWinLossCurrLst.Add(_rec.wCurrCode);
                        if (!compWinLossCurrChipLst.Contains(_rec.wCurrCode + " " + _rec.wChipType))
                            compWinLossCurrChipLst.Add(_rec.wCurrCode + " " + _rec.wChipType);
                        if (!rollingCurrChipLst.Contains(_rec.wCurrCode + " " + _rec.wChipType + " " + Lang.wRolling))
                            rollingCurrChipLst.Add(_rec.wCurrCode + " " + _rec.wChipType + " " + Lang.wRolling);
                        if (!rollingChipLst.Contains(_rec.wChipType))
                            rollingChipLst.Add(_rec.wChipType);
                        if (!winLossCompLst.Contains(_rec.wCompName))
                            winLossCompLst.Add(_rec.wCompName);
                        if (!winLossCurrChipCompLst.Contains(_rec.wCompName + " " + _rec.wCurrCode + " " + _rec.wChipType + " " + Lang.typeWINLOSE_Core)) {
                            winLossCurrChipCompLst.Add(_rec.wCompName + " " + _rec.wCurrCode + " " + _rec.wChipType + " " + Lang.typeWINLOSE_Core);
                        }
                        if (!buyChipCurrChipCompLst.Contains(_rec.wCompName + " " + _rec.wCurrCode + " " + _rec.wChipType + " " + Lang.txtBuyChipAmt)) {
                            buyChipCurrChipCompLst.Add(_rec.wCompName + " " + _rec.wCurrCode + " " + _rec.wChipType + " " + Lang.txtBuyChipAmt);
                        }
                    }
                    var tmpLst = winLossCurrChipCompLst.Concat(buyChipCurrChipCompLst).Concat(rollingCurrChipLst).ToList();

                    foreach (string _currCode in compWinLossCurrLst) {
                        foreach (var _item in tmpLst) {
                            if (_item.Contains(_currCode)) {
                                if (!allCurrChipCompDict.ContainsKey(_currCode)) {
                                    var _tmpLst = new List<string>();
                                    _tmpLst.Add(_item);
                                    allCurrChipCompDict.Add(_currCode, _tmpLst);
                                } else {
                                    allCurrChipCompDict[_currCode].Add(_item);
                                }
                            }
                        }
                    }

                    #region header
                    int headerCol = 6;
                    foreach (string currCode in compWinLossCurrLst) {
                        _ws.Cells[6, headerCol].Value = currCode + " " + Lang.txtCasinoWinLossAmt;
                        _ws.Cells[6, headerCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        headerCol++;
                    }
                    foreach (string currCode in compWinLossCurrLst) {
                        _ws.Cells[6, headerCol].Value = currCode + " " + Lang.txtBuyChipAmt;
                        _ws.Cells[6, headerCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        headerCol++;
                    }
                    //null
                    headerCol++;

                    _ws.Cells[6, headerCol].Value = "當天上下水數";
                    _ws.Cells[6, headerCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    headerCol++;

                    _ws.Cells[6, headerCol].Value = "累計上下水數";
                    _ws.Cells[6, headerCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    headerCol++;

                    foreach (string chip in rollingChipLst) {
                        _ws.Cells[6, headerCol].Value = chip + " " + Lang.wRolling;
                        _ws.Cells[6, headerCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        headerCol++;
                    }

                    _ws.Cells[6, headerCol].Value = "當日轉碼數";
                    _ws.Cells[6, headerCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    headerCol++;

                    _ws.Cells[6, headerCol].Value = "累計轉碼數";
                    _ws.Cells[6, headerCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    headerCol++;

                    //null
                    headerCol++;

                    foreach (string currChip in compWinLossCurrChipLst) {
                        _ws.Cells[6, headerCol].Value = currChip + " " + Lang.typeWINLOSE_Core;
                        _ws.Cells[6, headerCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        headerCol++;
                    }
                    //null
                    headerCol++;

                    //foreach (string currChip in rollingCurrChipLst) {
                    //    _ws.Cells[6, headerCol].Value = currChip; // + " " + Lang.wRolling;
                    //    _ws.Cells[6, headerCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    //    headerCol++;
                    //}
                    ////null
                    //headerCol++;

                    foreach (var _currItemLst in allCurrChipCompDict) {
                        foreach (var _item in _currItemLst.Value) {
                            _ws.Cells[6, headerCol].Value = _item;
                            _ws.Cells[6, headerCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            headerCol++;
                        }

                        headerCol++;
                    }


                    #endregion header

                    foreach (KeyValuePair<DateTime, List<GetRptCompWinLossTranResult>> _dateItemLst in _dateDict) {
                        List<GetRptCompWinLossTranResult> _dateLst = _dateItemLst.Value;
                        GetRptCompWinLossTranResult _tmpDateItem = _dateLst.FirstOrDefault();
                        int _tmpCompNo = _tmpDateItem.wCompNo;
                        DateTime _tmpDate = _tmpDateItem.wDate;

                        Dictionary<string, decimal> _casinoWinLossDict = new Dictionary<string, decimal>();
                        Dictionary<string, decimal> _buyChipDict = new Dictionary<string, decimal>();
                        Dictionary<string, decimal> _winLossDict = new Dictionary<string, decimal>();
                        Dictionary<string, decimal> _rollingChipDict = new Dictionary<string, decimal>();
                        Dictionary<string, decimal> _rollingCurrCodeChip = new Dictionary<string, decimal>();

                        Dictionary<string, decimal> _currDict = new Dictionary<string, decimal>();
                        Dictionary<string, decimal> _winLossCompDict = new Dictionary<string, decimal>();
                        Dictionary<string, decimal> _buyChipCompDict = new Dictionary<string, decimal>();

                        decimal dailyBuyChipToCurrAmt = decimal.Zero;
                        decimal dailyCasinoWinLossToCurrAmt = decimal.Zero;
                        decimal dailyWinLossToCurrAmt = decimal.Zero;
                        decimal dailyRollingToCurrAmt = decimal.Zero;

                        foreach (GetRptCompWinLossTranResult _rec in _dateLst) {
                            if (!_casinoWinLossDict.ContainsKey(_rec.wCurrCode)) {
                                _casinoWinLossDict.Add(_rec.wCurrCode, _rec.wCasinoWinLossAmt);
                            } else {
                                _casinoWinLossDict[_rec.wCurrCode] += _rec.wCasinoWinLossAmt;
                            }

                            if (!_buyChipDict.ContainsKey(_rec.wCurrCode)) {
                                _buyChipDict.Add(_rec.wCurrCode, _rec.wBuyChipAmt);
                            } else {
                                _buyChipDict[_rec.wCurrCode] += _rec.wBuyChipAmt;
                            }

                            if (!_winLossDict.ContainsKey(_rec.wCurrCode + " " + _rec.wChipType)) {
                                _winLossDict.Add(_rec.wCurrCode + " " + _rec.wChipType, _rec.wWinLossAmt);
                            } else {
                                _winLossDict[_rec.wCurrCode + " " + _rec.wChipType] += _rec.wWinLossAmt;
                            }

                            if (!_winLossCompDict.ContainsKey(_rec.wCompName + " " + _rec.wCurrCode + " " + _rec.wChipType + " " + Lang.typeWINLOSE_Core)) {
                                _winLossCompDict.Add(_rec.wCompName + " " + _rec.wCurrCode + " " + _rec.wChipType + " " + Lang.typeWINLOSE_Core, _rec.wWinLossAmt);
                            } else {
                                _winLossCompDict[_rec.wCompName + " " + _rec.wCurrCode + " " + _rec.wChipType + " " + Lang.typeWINLOSE_Core] += _rec.wWinLossAmt;
                            }

                            if (!_buyChipCompDict.ContainsKey(_rec.wCompName + " " + _rec.wCurrCode + " " + _rec.wChipType + " " + Lang.txtBuyChipAmt)) {
                                _buyChipCompDict.Add(_rec.wCompName + " " + _rec.wCurrCode + " " + _rec.wChipType + " " + Lang.txtBuyChipAmt, _rec.wBuyChipAmt);
                            } else {
                                _buyChipCompDict[_rec.wCompName + " " + _rec.wCurrCode + " " + _rec.wChipType + " " + Lang.txtBuyChipAmt] += _rec.wBuyChipAmt;
                            }

                            dailyBuyChipToCurrAmt += _rec.wBuyChipToCurrAmt ?? 0;
                            dailyCasinoWinLossToCurrAmt += _rec.wCasinoWinLossToCurrAmt ?? 0;
                            dailyWinLossToCurrAmt += _rec.wWinLossToCurrAmt ?? 0;
                        }

                        foreach (var _itemList in allCurrChipCompDict) {
                            foreach (var _header in _itemList.Value) {
                                foreach (var _item in _winLossCompDict) {
                                    if (_item.Key.Contains(_header)) {
                                        if (!_currDict.ContainsKey(_header)) {
                                            _currDict.Add(_header, _item.Value);
                                        }
                                    }
                                }
                                foreach (var _item in _buyChipCompDict) {
                                    if (_item.Key.Contains(_header)) {
                                        if (!_currDict.ContainsKey(_header)) {
                                            _currDict.Add(_header, _item.Value);
                                        }
                                    }
                                }
                            }

                        }

                        List<GetRptCompWinLossTran_RollingResult> _dateRollingLst = _allRollingLst.Where(s => s.wCompNo == _tmpCompNo && s.wDate == _tmpDate).ToList();
                        foreach (GetRptCompWinLossTran_RollingResult _rec in _dateRollingLst) {
                            if (!_rollingChipDict.ContainsKey(_rec.wCounterType)) {
                                _rollingChipDict.Add(_rec.wCounterType, _rec.wRollingToCurrAmt ?? 0);
                            } else {
                                _rollingChipDict[_rec.wCounterType] += _rec.wRollingToCurrAmt ?? 0;
                            }

                            if (!_rollingCurrCodeChip.ContainsKey(_rec.wCurrCode + " " + _rec.wCounterType + " " + Lang.wRolling)) {
                                _rollingCurrCodeChip.Add(_rec.wCurrCode + " " + _rec.wCounterType + " " + Lang.wRolling, _rec.wRollingCurrAmt ?? 0);
                            } else {
                                _rollingCurrCodeChip[_rec.wCurrCode + " " + _rec.wCounterType + " " + Lang.wRolling] += _rec.wRollingCurrAmt ?? 0;
                            }

                            dailyRollingToCurrAmt += _rec.wRollingToCurrAmt ?? 0;
                        }
                        mthBuyChipAmt += dailyBuyChipToCurrAmt;
                        mthCasinoWinLossAmt += dailyCasinoWinLossToCurrAmt;
                        mthRollingAmt += dailyRollingToCurrAmt;
                        mthWinLossAmt += dailyWinLossToCurrAmt;

                        foreach (var _currCodeLst in allCurrChipCompDict.Values) {
                            foreach (var _header in _currCodeLst) {
                                foreach (var _item in _rollingCurrCodeChip) {
                                    if (_item.Key.Contains(_header)) {
                                        if (!_currDict.ContainsKey(_header)) {
                                            _currDict.Add(_header, _item.Value);
                                        }
                                    }
                                }
                            }
                        }

                        //_currDict.ToList().ForEach(m => m.Value.OrderBy(d => d.Key));
                        //_currDict.OrderBy(p => p.Key);

                        #region Data
                        _ws.Cells[_rowNum, 0].Value = _tmpDate;
                        _ws.Cells[_rowNum, 0].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_rowNum, 1].Value = dailyCasinoWinLossToCurrAmt / baseAmt;
                        _ws.Cells[_rowNum, 1].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_rowNum, 2].Value = mthCasinoWinLossAmt / baseAmt;
                        _ws.Cells[_rowNum, 2].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_rowNum, 3].Value = Math.Round(dailyBuyChipToCurrAmt / baseAmt);
                        _ws.Cells[_rowNum, 3].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_rowNum, 4].Value = Math.Round(mthBuyChipAmt / baseAmt);
                        _ws.Cells[_rowNum, 4].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_rowNum, 5].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        //6 - 1 null
                        int columnNum = 6;
                        foreach (string currCode in compWinLossCurrLst) {
                            if (_casinoWinLossDict.ContainsKey(currCode))
                                _ws.Cells[_rowNum, columnNum].Value = _casinoWinLossDict[currCode] / baseAmt;
                            else
                                _ws.Cells[_rowNum, columnNum].Value = 0;
                            _ws.Cells[_rowNum, columnNum].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            columnNum++;
                        }
                        foreach (string currCode in compWinLossCurrLst) {
                            if (_buyChipDict.ContainsKey(currCode))
                                _ws.Cells[_rowNum, columnNum].Value = Math.Round(_buyChipDict[currCode] / baseAmt);
                            else
                                _ws.Cells[_rowNum, columnNum].Value = 0;
                            _ws.Cells[_rowNum, columnNum].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            columnNum++;
                        }
                        //null
                        //_ws.Cells[_rowNum, columnNum].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        columnNum++;

                        _ws.Cells[_rowNum, columnNum].Value = dailyWinLossToCurrAmt / baseAmt;
                        _ws.Cells[_rowNum, columnNum].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        columnNum++;

                        _ws.Cells[_rowNum, columnNum].Value = mthWinLossAmt / baseAmt;
                        _ws.Cells[_rowNum, columnNum].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        columnNum++;

                        foreach (string chip in rollingChipLst) {
                            if (_rollingChipDict.ContainsKey(chip))
                                _ws.Cells[_rowNum, columnNum].Value = Math.Round(_rollingChipDict[chip] / baseAmt);
                            else
                                _ws.Cells[_rowNum, columnNum].Value = 0;
                            _ws.Cells[_rowNum, columnNum].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            columnNum++;
                        }

                        _ws.Cells[_rowNum, columnNum].Value = Math.Round(dailyRollingToCurrAmt / baseAmt);
                        _ws.Cells[_rowNum, columnNum].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        columnNum++;

                        _ws.Cells[_rowNum, columnNum].Value = Math.Round(mthRollingAmt / baseAmt);
                        _ws.Cells[_rowNum, columnNum].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        columnNum++;

                        //null
                        _ws.Cells[_rowNum, columnNum].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        columnNum++;

                        foreach (string currChip in compWinLossCurrChipLst) {
                            if (_winLossDict.ContainsKey(currChip))
                                _ws.Cells[_rowNum, columnNum].Value = _winLossDict[currChip] / baseAmt;
                            else
                                _ws.Cells[_rowNum, columnNum].Value = 0;
                            _ws.Cells[_rowNum, columnNum].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            columnNum++;
                        }

                        //null
                        //_ws.Cells[_rowNum, columnNum].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        columnNum++;

                        //foreach (string currChip in rollingCurrChipLst) {
                        //    if (_rollingCurrCodeChip.ContainsKey(currChip))
                        //        _ws.Cells[_rowNum, columnNum].Value = _rollingCurrCodeChip[currChip] / baseAmt;
                        //    else
                        //        _ws.Cells[_rowNum, columnNum].Value = 0;
                        //    _ws.Cells[_rowNum, columnNum].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        //    columnNum++;
                        //}

                        ////null
                        ////_ws.Cells[_rowNum, columnNum].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        //columnNum++;

                        foreach (var _headerLst in allCurrChipCompDict.Values) {
                            foreach (var _header in _headerLst) {
                                foreach (var _rec in _currDict) {
                                    if (_rec.Key.Contains(_header)) {
                                        _ws.Cells[_rowNum, columnNum].Value = _header.Contains(Lang.txtBuyChipAmt) ? Math.Round(_currDict[_header] / baseAmt) : _currDict[_header] / baseAmt;

                                        break;
                                    } else {
                                        _ws.Cells[_rowNum, columnNum].Value = 0;
                                    }
                                }
                                _ws.Cells[_rowNum, columnNum].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                                columnNum++;
                            }
                            columnNum++;
                        }

                        //foreach (char _c in _ALChars) {
                        //    _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        //    _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";
                        //}

                        //foreach (char _c in _ALCharsM) {
                        //    _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        //    _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        //}

                        //foreach (char _c in _ALCharsT) {
                        //    _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        //    _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "yyyy/MM/dd";
                        //}

                        for (int i = 1; i <= columnNum; i++) {
                            
                            _ws.Cells[_rowNum, i].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            _ws.Cells[_rowNum, i].Style.NumberFormat = "#,##0;-#,##0";
                            //_ws.Cells[_rowNum, i].Value = Convert.ToDecimal(_ws.Cells[_rowNum, i].Value).ToString(ConstantString.STR_AMT_FORMAT_NoZero);
                            //ConstantString.STR_AMT_FORMAT_NoZero
                            //_ws.Cells[_rowNum, i].Style.NumberFormat = "#,##0.####;-#,##0.####";


                        }

                        _ws.Cells[_rowNum, 0].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells[_rowNum, 0].Style.NumberFormat = "yyyy/MM/dd";

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                        #endregion Data
                        //}
                        //int totRowNum = _rowNum + 1;
                        //string _totRowNumStr = totRowNum.ToString();
                        //_ws.Cells["C" + _totRowNumStr].Value = Share.Global.Func.GetValueByBase(mthWinLossAmt);
                        //_ws.Cells["E" + _totRowNumStr].Value = Share.Global.Func.GetValueByBase(mthBuyChipAmt * -1);
                        //totRowNum++;
                        //_totRowNumStr = totRowNum.ToString();
                        //_ws.Cells["D" + _totRowNumStr].Value = Share.Global.Func.GetValueByBase(mthWinLossAmt + (mthBuyChipAmt * -1));
                    }

                    List<int> _colToDel = new List<int>();

                    for (int c = 1; c < (headerCol - 1); c++) {
                        decimal sumAmt = decimal.Zero;
                        for (int r = _tempStartRowNum; r < _rowNum; r++) {
                            decimal _dValue = decimal.Zero;
                            if (_ws.Cells[r, c].Value != null && Decimal.TryParse(_ws.Cells[r, c].Value.ToString(), out _dValue)) {
                                try {
                                    sumAmt += _dValue;
                                } catch {

                                }
                            }
                        }
                        if (sumAmt != 0)
                            _ws.Cells[_rowNum, c].Value = sumAmt;

                        _ws.Cells[_rowNum, c].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        //_ws.Cells[_rowNum, c].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        _ws.Cells[_rowNum, c].Style.NumberFormat = "#,##0;-#,##0";
                        //_ws.Cells[_rowNum, c].Value = Convert.ToDecimal(_ws.Cells[_rowNum, c].Value).ToString(ConstantString.STR_AMT_FORMAT_NoZero);
                        _ws.Cells[_rowNum, c].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_rowNum, c].Style.Font.Weight = ExcelFont.BoldWeight;
                        // Add 0 value Column to list
                        var _colToStart = 6;
                        if (sumAmt == 0 && c >= _colToStart && _ws.Cells[6, c].Value != null)
                            _colToDel.Add(c);
                    }

                    //_colToDel.Add(0);
                    // Start delete Columns
                    var _sortedLst = _colToDel.OrderByDescending(p => p).ToList();
                    _sortedLst.ForEach(d => _ws.Columns[d].Delete());

                    // Re-insert to prevent deleted
                    _ws.Cells["G2"].Value = "列印日期 :";
                    _ws.Cells["G3"].Value = "列印地點 :";
                    _ws.Cells["H2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                    _ws.Cells["H3"].Value = __compMainName;

                    var cellRange = _ws.GetUsedCellRange(true);
                    for (var i = cellRange.FirstColumnIndex; i <= cellRange.LastColumnIndex; i++) {
                        _ws.Columns[i].AutoFit();
                    }
                }

                if (_allLst.Count == 0) {
                    _tempWS.Cells["A" + (_tempStartRowNum + 1).ToString()].Value = Lang.txtMsgNoRecord;
                } else {
                    __excel.Worksheets[0].Delete();
                }

                return ExportExcelStream(__excel);
                // end wcf*/
            } catch (Exception ex) {
                //  Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }




    }
}