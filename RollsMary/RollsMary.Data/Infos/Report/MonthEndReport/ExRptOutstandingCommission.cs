using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 未出糧報表
    /// ExRptOutstandingCommission
    /// </summary>
    public class ExRptOutstandingCommission : BaseExcelReport, IExcelReport {

        public ExRptOutstandingCommission(NameValueCollection valCollect) {
            __valCollect = valCollect;
            InitParam();
        }

        public byte[] ExportExcelReport() {
            string pToYearMth = "";
            if (__valCollect["pFromYearMth"] is string) pYearMth = __valCollect["pFromYearMth"].ToString();
            if (__valCollect["pToYearMth"] is string) pToYearMth = __valCollect["pToYearMth"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pLocationGrpName"] is string) pCompaniesStr = __valCollect["pLocationGrpName"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();

            string _Path = __currDirectory + "ExcelTemplate\\RptOutstandingCommission.xlsx";
            string _locationGrp = pLocationGrp;
            try {
                ReportInfo _info = new ReportInfo();
                List<GetCountryForReportResult> _locGrpLst = _info.GetCountryForReport(_locationGrp);
                var _CurLocGrplst = (from q in _locGrpLst
                                     where (q.wLocationGrp == _locationGrp || _locationGrp == "")
                                     select new Option() {
                                         Key = q.wLocationGrp,
                                         Title = q.wTitle
                                     }).ToList();

                _CurLocGrplst.Add(new Option() { Key = "", Title = Lang.txtRptComplex });
                //if (_locationGrp !="")

                int _CurWorksheets = 0;
                __excel.LoadXlsx(_Path, XlsxOptions.None);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //loop for add sheets

                foreach (var _Curr in _CurLocGrplst) {
                    _ws = __excel.Worksheets[0];
                    if (_CurWorksheets > 0) {
                        _ws = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_Curr.Title) ? "NIL" : _Curr.Title, _ws);
                    } else {
                        _ws.Name = string.IsNullOrWhiteSpace(_Curr.Title) ? "NIL" : _Curr.Title;
                    }
                    _CurWorksheets++;
                }

                // Reset Sheet number
                _CurWorksheets = 0;

                // _locationGrp = pLocationGrp;
                List<GetRptOutstandingCommResult> Lst = _info.GetRptOutstandingComm(pYearMth, pToYearMth, pAgentCodeIn, pLineGrp, pLocationGrp, pIncludeInactiveAccount);

                foreach (var _Curr in _CurLocGrplst) {
                    _locationGrp = _Curr.Key;
                    List<GetRptOutstandingCommResult> _rtnLst = Lst.Where(x => x.wLocationGrp == _locationGrp).ToList();

                    _ws = __excel.Worksheets[_CurWorksheets];
                    //  __excel = ExcelFile.Load(_templatePath);
                    //  ExcelWorksheet _ws = __excel.Worksheets[0];

                    _ws.Cells["A1"].Value = __compGroupName + Lang.rOutstandingCommission;
                    // _ws.Cells["B2"].Value = pCompaniesStr;
                    _ws.Cells["B2"].Value = _ws.Name;
                    _ws.Cells["B3"].Value = Lang.txtFr + " " + pYearMth + " " + Lang.txtTo + " " + pToYearMth;
                    _ws.Cells["I2"].Value = __compMainName;
                    _ws.Cells["I3"].Value = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATEMINUTE);

                    int _startRow = 5;
                    int _currRow = _startRow;
                    char[] _numCells = "FGHI".ToCharArray();

                    if (_rtnLst != null && _rtnLst.Count() > 0) {
                        foreach (GetRptOutstandingCommResult item in _rtnLst) { //.OrderBy(q => q.wDate)

                            _ws.Cells["A" + _currRow].Value = item.wAgentCode_Display;
                            _ws.Cells["B" + _currRow].Value = item.wAgentCName;
                            _ws.Cells["C" + _currRow].Value = item.wYearMth;
                            _ws.Cells["D" + _currRow].Value = item.wLocationName;
                            _ws.Cells["E" + _currRow].Value = item.wCurrCode;
                            _ws.Cells["F" + _currRow].Value = (item.wCommissionCutoff / 10000) ?? 0;
                            _ws.Cells["G" + _currRow].Value = (item.wCommissionCutoffHKD / 10000) ?? 0;
                            _ws.Cells["H" + _currRow].Value = (item.wBFExpAmt / 10000) ?? 0;
                            _ws.Cells["I" + _currRow].Value = (item.wIOUAmt / 10000) ?? 0;

                            foreach (var charV in _numCells) {
                                _ws.Cells[charV + _currRow].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                            }
                            _currRow++;
                        }

                    } else {
                        _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                    }
                    _CurWorksheets++;
                }


            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return ExportExcelStream(__excel);
        }
    }
}