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
    /// 80.股東個人交貨月報表(Summary)
    /// </summary>
    public class ExRptOperateCapitalTranMonthlyReportSummary : BaseExcelReport, IExcelReport {

        public ExRptOperateCapitalTranMonthlyReportSummary(NameValueCollection valCollect) {
            __valCollect = valCollect;
            InitParam();
        }

        public byte[] ExportExcelReport() {
            int _sBase = 10000;
            int pIntroduceMode = 0;
            long pOperateCompRID = 0;
            string pIncludeInfo = "";
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pIsSummary"] is string) pIsSummary = __valCollect["pIsSummary"].ToString();
            if (__valCollect["pIntroduceMode"] is string) int.TryParse(__valCollect["pIntroduceMode"].ToString(), out pIntroduceMode);
            if (__valCollect["pOperateCompRID"] is string) long.TryParse(__valCollect["pOperateCompRID"].ToString(), out pOperateCompRID);
            if (__valCollect["pIncludeInfo"] is string) pIncludeInfo = __valCollect["pIncludeInfo"].ToString();

            pIncludeInfo = RollsMary.Share.Global.OptionLst.OperateInfoDetailOptLst.Options.Where(p => p.Key == pIntroduceMode.ToString()).Select(P => P.Title).FirstOrDefault();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptOperateCapitalTranMonthlySummary.xlsx";
            try {
                string _msg = string.Empty;
                ReportInfo _info = new ReportInfo();
                if (pFDate == null && pTDate == null) {

                    OP_GetSettlePeriodByYearMthResult _result = _info.OP_GetSettlePeriodByYearMth(pYearMth, ref _msg).FirstOrDefault();
                    if (_msg == "OK" && _result != null) {
                        pFDate = _result.wStartDate;
                        pTDate = _result.wEndDate;
                    }
                }
                DataTable _OperateCapitalTable = new DataTable();
                _OperateCapitalTable = _info.GetRptOperateCapitalByMonthlyTable(pAgentCodeIn, pYearMth, pFDate, pTDate, pIsSummary, pIntroduceMode, pOperateCompRID);

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                _ws.Cells["A1"].Value = ((DateTime)pFDate).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY) + Lang.global_txtTo + ((DateTime)pTDate).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
                _ws.Cells["K1"].Value = ((DateTime)pTDate).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
                _ws.Cells["G1"].Value = pIncludeInfo;

                int _startRow = 3;
                string prevAgentCodeIn = "";
                decimal? _wRollingRateGrandTotal = 0;
                decimal? _wRealWinLossHKDGrandTotal = 0;
                decimal? _wRollingRate_DailyGrandTotal = 0;
                decimal? _wRealWinLossHKD_DailyGrandTotal = 0;
                //char[] borderCells = "HIJKLM".ToCharArray();
                if (_OperateCapitalTable != null && _OperateCapitalTable.Rows.Count > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();

                    foreach (DataRow item in _OperateCapitalTable.Rows) {
                        //if (item["wOperateTranRID"] != null) {
                        _ws.Cells["A" + _rowNumStr].Value = item["wAgentType"];
                        _ws.Cells["B" + _rowNumStr].Value = item["wIntroducerCode"];
                        _ws.Cells["C" + _rowNumStr].Value = item["wIntroducerCode_Old"];
                        _ws.Cells["D" + _rowNumStr].Value = item["wIntroducerCode_Display"];
                        _ws.Cells["E" + _rowNumStr].Value = item["wIntroducerCName"];
                        _ws.Cells["F" + _rowNumStr].Value = (Utils.StringToDecimal(item["wShare"]) == 0) ? 0 : Utils.StringToDecimal(item["wShare"]) / 10 / _sBase;
                        CheckCell(_ws, "F", _rowNumStr);
                        _ws.Cells["G" + _rowNumStr].Value = (Utils.StringToDecimal(item["wShare"]) == 0) ? 0 : Utils.StringToDecimal(item["wShare"]) / _sBase;
                        CheckCell(_ws, "G", _rowNumStr);
                        _ws.Cells["H" + _rowNumStr].Value = (Utils.StringToDecimal(item["wRollingRate"]) == 0) ? 0 : Utils.StringToDecimal(item["wRollingRate"]) / _sBase;
                        CheckCell(_ws, "H", _rowNumStr);
                        _ws.Cells["I" + _rowNumStr].Value = (Utils.StringToDecimal(item["wRealWinLossHKD"]) == 0) ? 0 : Utils.StringToDecimal(item["wRealWinLossHKD"]) / _sBase;
                        CheckCell(_ws, "I", _rowNumStr);
                        _ws.Cells["J" + _rowNumStr].Value = (Utils.StringToDecimal(item["wRollingRate_Daily"]) == 0) ? 0 : Utils.StringToDecimal(item["wRollingRate_Daily"]) / _sBase;
                        CheckCell(_ws, "J", _rowNumStr);
                        _ws.Cells["K" + _rowNumStr].Value = (Utils.StringToDecimal(item["wRealWinLossHKD_Daily"]) == 0) ? 0 : Utils.StringToDecimal(item["wRealWinLossHKD_Daily"]) / _sBase;
                        CheckCell(_ws, "K", _rowNumStr);
                        //}
                        _wRollingRateGrandTotal += (Utils.StringToDecimal(item["wRollingRate"]) == 0) ? 0 : Utils.StringToDecimal(item["wRollingRate"]) / _sBase;
                        _wRealWinLossHKDGrandTotal += (Utils.StringToDecimal(item["wRealWinLossHKD"]) == 0) ? 0 : Utils.StringToDecimal(item["wRealWinLossHKD"]) / _sBase;
                        _wRollingRate_DailyGrandTotal += (Utils.StringToDecimal(item["wRollingRate_Daily"]) == 0) ? 0 : Utils.StringToDecimal(item["wRollingRate_Daily"]) / _sBase;
                        _wRealWinLossHKD_DailyGrandTotal += (Utils.StringToDecimal(item["wRealWinLossHKD_Daily"]) == 0) ? 0 : Utils.StringToDecimal(item["wRealWinLossHKD_Daily"]) / _sBase;

                        prevAgentCodeIn = item["wAgentCodeIn"].ToString();
                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                    _rowNum++;
                    _rowNumStr = _rowNum.ToString();
                    foreach (var charV in "FGHIJK") {
                        _ws.Cells[charV + _rowNumStr].Style.FillPattern.SetSolid(Color.LightGreen);
                    }
                    _ws.Cells["G" + _rowNumStr].Value = Lang.global_txtAll + Lang.txtSum + ":";
                    _ws.Cells["H" + _rowNumStr].Value = _wRollingRateGrandTotal;
                    CheckCell(_ws, "H", _rowNumStr);
                    _ws.Cells["I" + _rowNumStr].Value = _wRealWinLossHKDGrandTotal;
                    CheckCell(_ws, "I", _rowNumStr);
                    _ws.Cells["J" + _rowNumStr].Value = _wRollingRate_DailyGrandTotal;
                    CheckCell(_ws, "J", _rowNumStr);
                    _ws.Cells["K" + _rowNumStr].Value = _wRealWinLossHKD_DailyGrandTotal;
                    CheckCell(_ws, "K", _rowNumStr);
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