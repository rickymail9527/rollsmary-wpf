using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 直接授信批額過期表
    /// Export64RptCreditTran
    /// </summary>
    public class ExRptCreditIsDirectAccExpire : BaseExcelReport, IExcelReport {

        public ExRptCreditIsDirectAccExpire(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            decimal _base = 10000;
            string _pIncludeAll = String.Empty;
            string _pDirectCreditAcc = String.Empty;
            string _pDisplayInactiveAccount = String.Empty;
            string _pNoBadDebts = String.Empty;

            try {
                if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString()) ?? DateTime.UtcNow.AddHours(8);
                if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString()) ?? DateTime.UtcNow.AddHours(8);
                if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
                //if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
                if (__valCollect["pIncludeAll"] is string) _pIncludeAll = __valCollect["pIncludeAll"].ToString();
                if (__valCollect["pDirectCreditAcc"] is string) _pDirectCreditAcc = __valCollect["pDirectCreditAcc"].ToString();
                if (__valCollect["pDisplayInactiveAccount"] is string) _pDisplayInactiveAccount = __valCollect["pDisplayInactiveAccount"].ToString();
                if (__valCollect["pNoBadDebts"] is string) _pNoBadDebts = __valCollect["pNoBadDebts"].ToString();
                if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();

                if (pFDate == null)
                    pFDate = new DateTime(1911, 1, 1);
                if (pTDate == null)
                    pTDate = __localDateTimeNow;

                if (_pDirectCreditAcc == "N")
                    _pDirectCreditAcc = "";
                if (_pIncludeAll == "N")
                    _pIncludeAll = "";

                var _info = new ReportInfo();
                __compGroupName = _info.GetSysValueByItemCode("COMPANY_GROUP");

                List<GetRptCreditIsDirectAccExpireResult> _CreditIsDirectAccExpireLst = _info.GetRptCreditIsDirectAccExpire(pFDate, pTDate, pYearMth, _pIncludeAll, _pDirectCreditAcc, _pDisplayInactiveAccount, _pNoBadDebts, pLineGrp);

                string _templatePath = __currDirectory + "ExcelTemplate\\RptCreditIsDirectAccExpire.xlsx"; //Server.MapPath("~/ExcelTemplate/RptCreditTran.xlsx");
                __excel = ExcelFile.Load(_templatePath);

                ExcelWorksheet _tempWS = __excel.Worksheets[0];
                //_ws.Cells["A2"].Value += " 由 " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATE));
                // 借貸批額報表
                _tempWS.Cells["B2"].Value = Lang.txtFr + pFDate.Value.ToString(ConstantString.STR_DATE) + Lang.global_txtTo + pTDate.Value.ToString(ConstantString.STR_DATE);
                _tempWS.Cells["B3"].Value += " " + __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE) + " (" + __compMainName + ")";

                int _startRow = 5;
                ExcelWorksheet _ws = __excel.Worksheets[0];
                if (_CreditIsDirectAccExpireLst.Count > 0) {

                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    foreach (var _i in _CreditIsDirectAccExpireLst) {
                        // _ws.Cells["A" + _rowNumStr].Value = item.wDate.ToString(ConstantString.STR_DATE);
                        _ws.Cells["A" + _rowNumStr].Value = _i.wAgentCode_Display;
                        _ws.Cells["B" + _rowNumStr].Value = _i.wAgentCName;
                        _ws.Cells["C" + _rowNumStr].Value = _i.wCountry;
                        _ws.Cells["D" + _rowNumStr].Value = _i.wCapitalAmt / _base;
                        _ws.Cells["E" + _rowNumStr].Value = _i.wCreditAmt / _base;
                        _ws.Cells["F" + _rowNumStr].Value = _i.wCreditCapitalAmt / _base;
                        _ws.Cells["G" + _rowNumStr].Value = _i.wForeignCapitalAmt / _base;
                        _ws.Cells["H" + _rowNumStr].Value = _i.wMthInterestAmt / _base;
                        _ws.Cells["I" + _rowNumStr].Value = _i.wCashLoanAmt / _base;
                        _ws.Cells["J" + _rowNumStr].Value = _i.wCreditAmtYellow / _base;
                        _ws.Cells["K" + _rowNumStr].Value = _i.wCreditAmtForeign / _base;
                        _ws.Cells["L" + _rowNumStr].Value = _i.wTotCreditAmt / _base;
                        _ws.Cells["M" + _rowNumStr].Value = (_i.wCreditExpiryDate ?? DateTime.UtcNow.AddHours(8)).ToString(ConstantString.STR_DATE);
                        _ws.Cells["N" + _rowNumStr].Value = _i.wRollingAmt / _base;
                        _ws.Cells["O" + _rowNumStr].Value = _i.wCustWinLossAmt / _base;
                        _ws.Cells["P" + _rowNumStr].Value = _i.wIOUTypeCReturnAmt / _base;
                        _ws.Cells["Q" + _rowNumStr].Value = _i.wFreezeAmt / _base;
                        _ws.Cells["R" + _rowNumStr].Value = _i.wOutStanding / _base;
                        _ws.Cells["S" + _rowNumStr].Value = _i.wOutStandingExpire / _base;
                        _ws.Cells["T" + _rowNumStr].Value = (_i.wUpdDt ?? DateTime.UtcNow.AddHours(8)).ToString(ConstantString.STR_DATETIME);

                        char[] _ALChars = "IJ".ToCharArray();

                        foreach (char _c in _ALChars) {
                            _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,#0.0###";
                            _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        }

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.global_msgNoRecord;
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;
        }
    }
}