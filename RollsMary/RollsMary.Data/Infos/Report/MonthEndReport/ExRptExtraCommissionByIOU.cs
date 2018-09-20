using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Models;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 月結特批佣金報表
    /// ExRptExtraCommissionByIOU
    /// </summary>
    public class ExRptExtraCommissionByIOU : BaseExcelReport, IExcelReport {

        public ExRptExtraCommissionByIOU(NameValueCollection valCollect) {
            __valCollect = valCollect;
            InitParam();
        }

        public byte[] ExportExcelReport() {
            string pYearMth = "";
            if (__valCollect["pCompanies"] is string) pCompanies = __valCollect["pCompanies"].ToString(); ;
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pRefNo"] is string) pRefNo = __valCollect["pRefNo"].ToString();
            if (__valCollect["pSettleDate"] is string) DateTime.TryParse(__valCollect["pSettleDate"].ToString(), out pSettleDate);
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            // if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();

            string _Path = __currDirectory + "ExcelTemplate\\RptExtraCommissionByIOU.xlsx";
            string _locationGrp = pLocationGrp;
            try {
                ReportInfo _info = new ReportInfo();
                List<GetExtraCommissionByIOUReportResult> Lst = _info.GetExtraCommissionByIOUReport(pLocationGrp, pCompNo, pAgentCodeIn, pYearMth, pRefNo, pSettleDate, pLineGrp);


                __excel = ExcelFile.Load(_Path);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                string _locationGrpCName = "";
                string _compCName = "";
                int _wCompNo;
                if (string.IsNullOrEmpty(pLocationGrp)) {
                    _locationGrpCName = Lang.global_txtAll;
                } else {
                    _locationGrpCName = _info.GetRptFnLocationGrpCName(pLocationGrp);
                }

                if (pCompanies == null || pCompanies == "" || pCompanies == "0") {
                    _compCName = Lang.txtSearchComboEmpty;
                } else {
                    int.TryParse(pCompanies, out _wCompNo);
                    _compCName = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, _wCompNo, StatusType.ALL);
                }

                _ws.Cells["A1"].Value = __compGroupName + Lang.rExtraCommissionByIOU;
                _ws.Cells["B2"].Value = _locationGrpCName;
                _ws.Cells["B3"].Value = pYearMth;
                _ws.Cells["E2"].Value = _compCName;
                _ws.Cells["E3"].Value = pSettleDate.ToString("yyyy-MM-dd");
                _ws.Cells["L2"].Value = __compMainName;
                _ws.Cells["L3"].Value = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATEMINUTE);

                int _startRow = 6;
                int _currRow = _startRow;
                char[] _numCells = "JKLMNOPQ".ToCharArray();
                int _base = 10000;
                //tring _stais
                if (Lst != null && Lst.Count() > 0) {
                    foreach (GetExtraCommissionByIOUReportResult item in Lst) { //.OrderBy(q => q.wDate)

                        _ws.Cells["A" + _currRow].Value = ((DateTime)item.wCurDateTime).ToString("yyyy-MM-dd");
                        _ws.Cells["B" + _currRow].Value = item.wAgentCode + " (" + item.wAgentName + ")";
                        _ws.Cells["C" + _currRow].Value = item.wIOURefNo;
                        _ws.Cells["D" + _currRow].Value = item.wLocationGrpName;
                        _ws.Cells["E" + _currRow].Value = item.wCompName;
                        _ws.Cells["F" + _currRow].Value = item.wBorrower;
                        _ws.Cells["G" + _currRow].Value = ((DateTime)item.wExpireDate).ToString("yyyy-MM-dd");
                        _ws.Cells["H" + _currRow].Value = item.wCreditDay;
                        _ws.Cells["I" + _currRow].Value = item.wCurrCode;
                        _ws.Cells["J" + _currRow].Value = item.wInterestAmt / _base;
                        _ws.Cells["K" + _currRow].Value = (item.wIOUAmount / _base);
                        _ws.Cells["L" + _currRow].Value = (item.wOutstandingAmt / _base);
                        _ws.Cells["M" + _currRow].Value = (item.wI_Roll / _base);
                        _ws.Cells["N" + _currRow].Value = item.wI_RollRate;
                        _ws.Cells["O" + _currRow].Value = (item.wCI_Roll / _base);
                        _ws.Cells["P" + _currRow].Value = item.wIOURateDiff;
                        _ws.Cells["Q" + _currRow].Value = (item.wTotIOURateDiff / _base);

                        if (item.wIsSettle == "C") {
                            _ws.Cells["R" + _currRow].Value = Lang.global_eSettleTranStatusOpt_C;
                        } else if (item.wIsSettle == "O") {
                            _ws.Cells["R" + _currRow].Value = Lang.global_eSettleTranStatusOpt_O;
                        } else if (item.wIsSettle == "H") {
                            _ws.Cells["R" + _currRow].Value = Lang.txtStatus_Hold;
                        }

                        foreach (var charV in _numCells) {
                            _ws.Cells[charV + _currRow].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        }
                        _currRow++;
                    }

                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return ExportExcelStream(__excel);
        }
    }
}