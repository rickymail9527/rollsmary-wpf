using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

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
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();

            // if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();

            string _Path = __currDirectory + "ExcelTemplate\\RptExtraCommissionByIOU.xlsx";
            string _locationGrp = pLocationGrp;
            try {
                ReportInfo _info = new ReportInfo();
                List<GetExtraCommissionByIOUReportResult> Lst = _info.GetExtraCommissionByIOUReport(pLocationGrp, pCompNo, pAgentCodeIn, pYearMth, pRefNo, pSettleDate, pLineGrp, pIncludeInactiveAccount);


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
                _ws.Cells["F2"].Value = _compCName;
                _ws.Cells["F3"].Value = pSettleDate.ToString("yyyy-MM-dd");
                _ws.Cells["Q2"].Value = __compMainName;
                _ws.Cells["Q3"].Value = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATEMINUTE);

                int _startRow = 6;
                int _currRow = _startRow;
                char[] _numCells = "CKLMNOPQR".ToCharArray();
                int _base = 10000;
                int _CurWorksheets = 0;
                string[] _rptStatusList = { "SETTLED", "DEDUCTED", "NONEXPIRED" };
                string[] _rptStatusNameList = { Lang.global_eSettleTranStatusOpt_C, Lang.txtDeducted, Lang.txtNonExpired };
                ExcelWorksheet _sheet = __excel.Worksheets[0];

                //loop for add sheets               

                foreach (var _sheetNo in _rptStatusList) {
                    _sheet = __excel.Worksheets[0];
                    if (_CurWorksheets > 0) {
                        _sheet = __excel.Worksheets.AddCopy(_rptStatusNameList[_CurWorksheets], _sheet);
                    } else {
                        _sheet.Name = _rptStatusNameList[_CurWorksheets];
                    }
                    _CurWorksheets++;
                }

                if (Lst != null && Lst.Count() > 0) {
                    _CurWorksheets = 0;
                    foreach (string _rptStatus in _rptStatusList) {
                        _sheet = __excel.Worksheets[_CurWorksheets];
                        _currRow = _startRow;
                        foreach (GetExtraCommissionByIOUReportResult item in Lst.Where(q => q.wRptStatus == _rptStatus).ToList().OrderBy(s => s.wCurDateTime)) {

                            _sheet.Cells["A" + _currRow].Value = ((DateTime)item.wCurDateTime).ToString("yyyy-MM-dd");
                            _sheet.Cells["B" + _currRow].Value = item.wAgentCode + " (" + item.wAgentName + ")";
                            _sheet.Cells["C" + _currRow].Value = (item.wRolling / _base);
                            _sheet.Cells["D" + _currRow].Value = item.wIOURefNo;
                            _sheet.Cells["E" + _currRow].Value = item.wLocationGrpName;
                            _sheet.Cells["F" + _currRow].Value = item.wCompName;
                            _sheet.Cells["G" + _currRow].Value = item.wBorrower;
                            _sheet.Cells["H" + _currRow].Value = ((DateTime)item.wExpireDate).ToString("yyyy-MM-dd");
                            _sheet.Cells["I" + _currRow].Value = item.wCreditDay;
                            _sheet.Cells["J" + _currRow].Value = item.wCurrCode;
                            _sheet.Cells["K" + _currRow].Value = item.wInterestAmt / _base;
                            _sheet.Cells["L" + _currRow].Value = (item.wIOUAmount / _base);
                            _sheet.Cells["M" + _currRow].Value = (item.wOutstandingAmt / _base);
                            _sheet.Cells["N" + _currRow].Value = (item.wI_Roll / _base);
                            _sheet.Cells["O" + _currRow].Value = item.wI_RollRateDiff;
                            _sheet.Cells["P" + _currRow].Value = (item.wCI_Roll / _base);
                            _sheet.Cells["Q" + _currRow].Value = item.wCI_RollRateDiff;
                            _sheet.Cells["R" + _currRow].Value = (item.wTotIOURateDiff / _base);

                            foreach (var charV in _numCells) {
                                _sheet.Cells[charV + _currRow].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                            }
                            _currRow++;
                        }
                        _CurWorksheets++;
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