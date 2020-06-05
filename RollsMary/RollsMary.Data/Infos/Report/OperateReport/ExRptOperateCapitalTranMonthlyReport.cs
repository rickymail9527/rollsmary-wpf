using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Specialized;
using System.Data;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 79.股東個人交貨月報表
    /// Export79RptOperateCapitalTranMonthly
    /// </summary>
    public class ExRptOperateCapitalTranMonthlyReport : BaseExcelReport, IExcelReport {

        public ExRptOperateCapitalTranMonthlyReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            InitParam();
        }

        public byte[] ExportExcelReport() {
            int _sBase = 10000;
            int pIntroduceMode = 0;
            long pOperateCompRID = 0;
            string pIncludeInfo = "";
            if (__valCollect["pAgentCodeIn"] is string && !string.IsNullOrEmpty(__valCollect["pAgentCodeIn"])) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pYearMth"] is string && !string.IsNullOrEmpty(__valCollect["pYearMth"])) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pFDate"] is string && !string.IsNullOrEmpty(__valCollect["pFDate"])) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string && !string.IsNullOrEmpty(__valCollect["pTDate"])) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pIsSummary"] is string && !string.IsNullOrEmpty(__valCollect["pIsSummary"])) pIsSummary = __valCollect["pIsSummary"].ToString();
            if (__valCollect["pIntroduceMode"] is string && !string.IsNullOrEmpty(__valCollect["pIntroduceMode"])) int.TryParse(__valCollect["pIntroduceMode"].ToString(), out pIntroduceMode);
            if (__valCollect["pOperateCompRID"] is string && !string.IsNullOrEmpty(__valCollect["pOperateCompRID"])) long.TryParse(__valCollect["pOperateCompRID"].ToString(), out pOperateCompRID);
            if (__valCollect["pIncludeInfo"] is string && !string.IsNullOrEmpty(__valCollect["pIncludeInfo"])) pIncludeInfo = __valCollect["pIncludeInfo"].ToString();

            pIncludeInfo = RollsMary.Share.Global.OptionLst.OperateInfoDetailOptLst.Options.Where(p => p.Key == pIntroduceMode.ToString()).Select(P => P.Title).FirstOrDefault();
            string _templatePath = __currDirectory + "ExcelTemplate\\RptOperateCapitalTranMonthly.xlsx";
            try {
                string _msg = string.Empty;
                //ReportOperateDbInfo _operateInfo = new ReportOperateDbInfo();
                ReportInfo _info = new ReportInfo();
                if (pFDate == null && pTDate == null) {

                    OP_GetSettlePeriodByYearMthResult _result = _info.OP_GetSettlePeriodByYearMth(pYearMth, ref _msg).FirstOrDefault();
                    if (_msg == "OK" && _result != null) {
                        pFDate = _result.wStartDate;
                        pTDate = _result.wEndDate;
                    }
                }
                DataTable _operateCapitalByMonthlyTable = new DataTable();
                _operateCapitalByMonthlyTable = _info.GetRptOperateCapitalByMonthlyTable(pAgentCodeIn, pYearMth, pFDate, pTDate, "N", pIntroduceMode, pOperateCompRID);
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //營運系統-->股東個人交貨月報表
                _ws.Cells["A1"].Value = __compGroupName + Lang.typeROPERATECAPITALTRANMRPT_Report;
                //_ws.Cells["B3"].Value = pYearMth.Substring(0, 4) + Lang.wYear + pYearMth.Substring(4, 2) + Lang.wMonth;
                //_ws.Cells["B3"].Value = ((DateTime)pFDate).ToString("yyyy/MM/dd");
                //_ws.Cells["C3"].Value = Lang.global_txtTo;
                _ws.Cells["D3"].Value = (Convert.ToDateTime(pFDate)).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY) + Lang.global_txtTo + (Convert.ToDateTime(pTDate)).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
                _ws.Cells["H3"].Value = pIncludeInfo;
                _ws.Cells["N3"].Value += __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["L3"].Value += __compMainName;

                int _startRow = 5;
                string prevAgentCodeIn = "";
                decimal _wRealWinLossHKDGrandTotal = 0;
                decimal _wRollingRateGrandTotal = 0;
                char[] borderCells = "HIJKLM".ToCharArray();
                if (_operateCapitalByMonthlyTable != null && _operateCapitalByMonthlyTable.Rows.Count > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    foreach (DataRow item in _operateCapitalByMonthlyTable.Rows) {
                        if (Convert.ToChar(item["wRptType"]) == 'B') {//Construct Header
                            _ws.Cells.GetSubrange("A" + _rowNum.ToString(), "N" + _rowNum.ToString()).Merged = true;
                            _ws.Cells["A" + _rowNum.ToString()].Style.FillPattern.SetSolid(Color.LightGray);
                            _ws.Cells["A" + _rowNum.ToString()].Value = String.Format(DbLang.wIntroducer + ": {0} ({1})", item["wIntroducerCode_Display"], item["wIntroducerCName"]);
                        } else if (Convert.ToChar(item["wRptType"]) == 'D') { // details
                            if (item["wOperateTranRID"] != null) {
                                _ws.Cells["A" + _rowNumStr].Value = string.IsNullOrEmpty(item["wEndDate"].ToString()) ? "" : (Convert.ToDateTime(item["wEndDate"].ToString())).ToString(ConstantString.STR_DATE);
                                _ws.Cells["B" + _rowNumStr].Value = item["wRefNo"];
                                _ws.Cells["C" + _rowNumStr].Value = item["wAgentCode_Display"];
                                _ws.Cells["D" + _rowNumStr].Value = item["wAgentCName"];
                                _ws.Cells["E" + _rowNumStr].Value = item["wGameSiteName"];
                                _ws.Cells["F" + _rowNumStr].Value = item["wCapitalCurrCName"];
                                if (Utils.StringToDecimal(item["wFxRate"]) != 0) {
                                    _ws.Cells["G" + _rowNumStr].Value = Utils.StringToDecimal(item["wFxRate"]);
                                }
                                if (Utils.StringToDecimal(item["wCapital"]) != 0) {
                                    _ws.Cells["H" + _rowNumStr].Value = Utils.StringToDecimal(item["wCapital"]) / _sBase;
                                }
                                _ws.Cells["H" + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";

                                if (Utils.StringToDecimal(item["wRatio"]) != 0) {
                                    _ws.Cells["I" + _rowNumStr].Value = Utils.StringToDecimal(item["wRatio"]);
                                }
                                _ws.Cells["I" + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";
                                if (Utils.StringToDecimal(item["wRolling"]) != 0) {
                                    _ws.Cells["J" + _rowNumStr].Value = Utils.StringToDecimal(item["wRolling"]) / _sBase;
                                }
                                _ws.Cells["J" + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";
                                if (Utils.StringToDecimal(item["wWinLoss"]) != 0) {
                                    _ws.Cells["K" + _rowNumStr].Value = Utils.StringToDecimal(item["wWinLoss"]) / _sBase;
                                }
                                if (Utils.StringToDecimal(item["wRealWinLossHKD"]) != 0) {
                                    _ws.Cells["L" + _rowNumStr].Value = Utils.StringToDecimal(item["wRealWinLossHKD"]) / _sBase;
                                }
                                if (Utils.StringToDecimal(item["wRollingRate"]) != 0) {
                                    _ws.Cells["M" + _rowNumStr].Value = Utils.StringToDecimal(item["wRollingRate"]) / _sBase;
                                }
                                if (Utils.StringToDecimal(item["wCommRate"]) != 0) {
                                    _ws.Cells["N" + _rowNumStr].Value = item["wCommRate"];
                                }
                            }
                        } else if (Convert.ToChar(item["wRptType"]) == 'S') { //SubTotal
                            foreach (var charV in "LM") {
                                _ws.Cells[charV + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                                _ws.Cells[charV + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
                            }
                            _ws.Cells.GetSubrange("F" + _rowNum.ToString(), "K" + _rowNum.ToString()).Merged = true;
                            _ws.Cells["J" + _rowNumStr].Value = String.Format("{0} ({1}), {2}:", item["wIntroducerCode_Display"], item["wIntroducerCName"], Lang.txtSum);
                            //Lang..txtOperateShareAmount + ": " + ((double)(item["wShare"] / _sBase)).ToString("#,##0.####") + Lang.global_txtTenk, Lang.txtSum);
                            _ws.Cells["J" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            if (Utils.StringToDecimal(item["wRealWinLossHKD"]) != 0) {
                                _ws.Cells["L" + _rowNumStr].Value = Utils.StringToDecimal(item["wRealWinLossHKD"]) / _sBase;
                            }
                            if (Utils.StringToDecimal(item["wRollingRate"]) != 0) {
                                _ws.Cells["M" + _rowNumStr].Value = Utils.StringToDecimal(item["wRollingRate"]) / _sBase;
                            }

                            _wRealWinLossHKDGrandTotal += (Utils.StringToDecimal(item["wRealWinLossHKD"]) == 0) ? 0 : Utils.StringToDecimal(item["wRealWinLossHKD"]) / _sBase;
                            _wRollingRateGrandTotal += (Utils.StringToDecimal(item["wRollingRate"]) == 0) ? 0 : Utils.StringToDecimal(item["wRollingRate"]) / _sBase;
                        } else if (Convert.ToChar(item["wRptType"]) == 'Z') { //GrandTotal
                            _rowNum--;
                            // _rowNumStr = _rowNum.ToString();
                        }
                        _ws.Cells["K" + _rowNumStr].Style.NumberFormat = _ws.Cells["L" + _rowNumStr].Style.NumberFormat = _ws.Cells["M" + _rowNumStr].Style.NumberFormat =
                        _ws.Cells["N" + _rowNumStr].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _rowNum++;
                        if (Convert.ToChar(item["wRptType"]) == 'S') _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                        prevAgentCodeIn = item["wAgentCodeIn"].ToString();
                    }
                    _rowNum++;
                    foreach (var charV in "IJKLMN") {
                        _ws.Cells[charV + _rowNumStr].Style.FillPattern.SetSolid(Color.LightGreen);
                    }
                    _ws.Cells["K" + _rowNumStr].Value = Lang.global_txtAll + Lang.txtSum + ":";
                    if (_wRealWinLossHKDGrandTotal != 0) {
                        _ws.Cells["L" + _rowNumStr].Value = _wRealWinLossHKDGrandTotal;
                    }
                    if (_wRollingRateGrandTotal != 0) {
                        _ws.Cells["M" + _rowNumStr].Value = _wRollingRateGrandTotal;
                    }

                    _ws.Cells["L" + _rowNumStr].Style.NumberFormat = _ws.Cells["M" + _rowNumStr].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.WriteEvtLog(ex.Message, ex);
            }

            return __streamArr;
        }

    }
}