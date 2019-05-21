using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportAccountContext;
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
    /// 理應匯差表
    /// RptGAccountRateDiff
    /// </summary>
    public class ExRptGAccountRateDiff : BaseExcelReport, IExcelReport {
        public ExRptGAccountRateDiff(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pChipType = "";

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pCompNo"] is string) if (!Int32.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo)) pCompNo = -1;
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pChipType"] is string) pChipType = __valCollect["pChipType"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptAccountRateDiff.xlsx";

            try {

                ReportInfo _info = new ReportInfo();
                ReportAccountInfo _infoAccount = new ReportAccountInfo();

                List<GetRptAccountRateDiffResult> Lst = new List<GetRptAccountRateDiffResult>();

                Lst = _infoAccount.GetRptAccountRateDiff(pLocationGrp, pCompNo, pAgentCodeIn, pFDate ?? new DateTime(1900, 1, 1), pTDate ?? new DateTime(1900, 1, 1), pLineGrp, pChipType);

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                int _sBase = 10000;

                _ws.Cells["B2"].Value = Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATE)) + " " + Lang.txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATE));
                _ws.Cells["W2"].Value = __compMainName;
                _ws.Cells["W3"].Value = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATEMINUTE);

                int _startRow = 5;
                int _currRow = _startRow;
                int _SubcurrRow = _startRow;

                if (Lst != null && !Lst.Count.Equals(0)) {
                    List<GetRptAccountRateDiffResult> _grplst = Lst.GroupBy(p => new { p.wRollTranNo, p.wDate }).OrderBy(p => p.Key.wDate).Select(p => p.First()).ToList();
                    foreach (GetRptAccountRateDiffResult item in _grplst) { //.OrderBy(q => q.wDate)
                        List<GetRptAccountRateDiffResult> _sublst = Lst.Where(q => q.wRollTranNo == item.wRollTranNo && q.wDate == item.wDate).GroupBy(p => new { p.wCustRowID }).OrderBy(p => p.Key.wCustRowID).Select(p => p.First()).ToList();
                        foreach (GetRptAccountRateDiffResult subItem in _sublst) { //.OrderBy(q => q.wDate)
                            _ws.Cells["A" + _currRow].Value = subItem.wAgentCode;
                            _ws.Cells["B" + _currRow].Value = subItem.wCardCode;
                            _ws.Cells["C" + _currRow].Value = subItem.wCompName;
                            _ws.Cells["D" + _currRow].Value = subItem.wDate.ToString(ConstantString.STR_DATE);
                            _ws.Cells["E" + _currRow].Value = subItem.wAgentName;
                            _ws.Cells["F" + _currRow].Value = subItem.wCapitalAmt;

                            _ws.Cells["G" + _currRow].Value = subItem.wCapitalRemark;
                            _ws.Cells["H" + _currRow].Value = subItem.wLeaveRemark;
                            _ws.Cells["I" + _currRow].Value = subItem.wCustRemark;
                            _ws.Cells["J" + _currRow].Value = (subItem.wStartTime == null) ? "" : subItem.wStartTime.Value.ToString(ConstantString.STR_DATEMINUTE);
                            _ws.Cells["K" + _currRow].Value = (subItem.wEndTime == null) ? "" : subItem.wEndTime.Value.ToString(ConstantString.STR_DATEMINUTE);
                            _ws.Cells["L" + _currRow].Value = subItem.wCurrCode;
                            _ws.Cells["M" + _currRow].Value = subItem.wWinLoss;
                            _ws.Cells["M" + _currRow].Style.NumberFormat = "#,##0.0###;-#,##0.0###";


                            _ws.Cells["N" + _currRow].Value = (subItem.wPlayType != null) ? Share.Global.OptionLst.PlayTypeLst.Options.Where(x => x.Key.Equals(subItem.wPlayType)).FirstOrDefault().Title : string.Empty;
                            //if (string.IsNullOrEmpty(subItem.wPlayType)) {
                            //    _ws.Cells["N" + _currRow].Value = Lang.emptyString;
                            //} else if (subItem.wPlayType == "LIVE") {
                            //    _ws.Cells["N" + _currRow].Value = Lang.txtLive;
                            //} else if (subItem.wPlayType == "LIVE_RM") {
                            //    _ws.Cells["N" + _currRow].Value = Lang.txtLive + " (" + Lang.txtGunnerMachine + ")";
                            //} else if (subItem.wPlayType == "TEL") {
                            //    _ws.Cells["N" + _currRow].Value = Lang.txtTel;
                            //} else if (subItem.wPlayType == "TEL_RM") {
                            //    _ws.Cells["N" + _currRow].Value = Lang.txtTel + " (" + Lang.txtGunnerMachine + ")";
                            //}
                            if (subItem.wStatus.ToString() == "O") {
                                _ws.Cells["O" + _currRow].Value = Lang.txtOnSite;
                            } else {
                                _ws.Cells["O" + _currRow].Value = Lang.txtOutSite;
                            }
                            _ws.Cells["P" + _currRow].Value = subItem.wRefNoBPlay;
                            _ws.Cells["Q" + _currRow].Value = subItem.wChipCode;
                            _ws.Cells["R" + _currRow].Value = subItem.wShowType;//2019-04-16 加數類Column 分返E, BE, BEX

                            _currRow++;
                        }
                        int _iouCurrRow = _SubcurrRow;

                        List<GetRptAccountRateDiffResult> _ioulst = Lst.Where(q => q.wRollTranNo == item.wRollTranNo).GroupBy(p => new { p.wIOURowID }).Select(p => p.First()).ToList();
                        _ioulst = (from e in _ioulst
                                   orderby e.wIOURefNo, e.wTranType, e.wIOUDateTime
                                   select e).ToList();
                        foreach (GetRptAccountRateDiffResult subItem in _ioulst) { //.OrderBy(q => q.wDate)
                            if (!string.IsNullOrEmpty(subItem.wIOURefNo)) {
                                _ws.Cells["T" + _iouCurrRow].Value = subItem.wIOUDateTime.Value.ToString(ConstantString.STR_DATEMINUTE);
                                if (subItem.wTranType == "IO" || subItem.wTranType == "SO" || subItem.wTranType == "CIO" || subItem.wTranType == "PO") {
                                    _ws.Cells["S" + _iouCurrRow].Value = subItem.wIOURefNo;
                                    _ws.Cells["U" + _iouCurrRow].Value = (double)subItem.wAmount / _sBase;
                                    _ws.Cells["U" + _iouCurrRow].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                                    _ws.Cells["V" + _iouCurrRow].Value = (double)subItem.wTotSetAmt / _sBase;
                                    _ws.Cells["V" + _iouCurrRow].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                                    _ws.Cells["W" + _iouCurrRow].Value = subItem.wFxRate;
                                    _ws.Cells["X" + _iouCurrRow].Value = (double)subItem.wAmountHKD / _sBase;
                                    _ws.Cells["X" + _iouCurrRow].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                                    _ws.Cells["Y" + _iouCurrRow].Value = (double)subItem.wTotSetAmtHKD / _sBase;
                                    _ws.Cells["Y" + _iouCurrRow].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                                } else {
                                    _ws.Cells["U" + _iouCurrRow].Value = ((double)subItem.wAmount * -1) / _sBase;
                                    _ws.Cells["U" + _iouCurrRow].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                                }

                                _iouCurrRow++;
                            }
                        }

                        if (_iouCurrRow > _currRow) {
                            _currRow = _iouCurrRow;
                        }
                        _currRow++;
                        //_ws.Cells.GetSubrangeRelative(_currRow - 1, 0, 11, 4).SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        for (int i = 3; i < 12; i++) {
                            ExcelCell _cell = _ws.Cells[_currRow - 1, i];
                            _cell.Style.FillPattern.SetSolid(Color.LightGray);

                        }
                        _ws.Cells["E" + _currRow].Value = Lang.txtSubTotal;
                        _ws.Cells["F" + _currRow].Value = _sublst.Sum(q => q.wCapitalAmt);
                        _ws.Cells["F" + _currRow].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        _ws.Cells["M" + _currRow].Value = _sublst.Sum(q => q.wWinLoss);
                        _ws.Cells["M" + _currRow].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        _currRow++;
                        _SubcurrRow = _currRow;
                    }

                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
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
