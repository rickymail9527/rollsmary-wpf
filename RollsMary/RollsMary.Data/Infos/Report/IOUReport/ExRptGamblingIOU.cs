using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {
    public class ExRptGamblingIOU : BaseExcelReport, IExcelReport {

        public ExRptGamblingIOU(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pCompLocation = "";
            string pCompLocationGrp = "";
            string pBorrower = "";

            if (__valCollect["pCurDateFrom"] is string) pFDate = Utils.StringToDateTime(__valCollect["pCurDateFrom"].ToString());//DateTime.TryParse(__valCollect["pFDate"].ToString(), out pFDate);
            if (__valCollect["pCurDateTo"] is string) pTDate = Utils.StringToDateTime(__valCollect["pCurDateTo"].ToString());//DateTime.TryParse(__valCollect["pTDate"].ToString(), out pTDate);
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pRefNo"] is string) pRefNo = __valCollect["pRefNo"].ToString();
            if (__valCollect["pCompLocation"] is string) pCompLocation = __valCollect["pCompLocation"].ToString();
            if (__valCollect["pCompLocationGrp"] is string) pCompLocationGrp = __valCollect["pCompLocationGrp"].ToString();
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pBorrower"] is string) pBorrower = __valCollect["pBorrower"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptGamblingIOU.xlsx";

            try {
                ReportInfo _info = new ReportInfo();
                //*wcf start
                if (pCompNo == 0) {
                    pCompaniesStr = Lang.global_txtAll;
                } else {
                    string _companiesStr = _info.GetRptFnCompaniesStr(string.Empty, string.Empty, pCompNo);
                    if (_companiesStr != null) {
                        pCompaniesStr = _companiesStr;
                    }
                }
                //else if (__wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).Any()) {
                //    pCompaniesStr = __wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).First().wCName;
                //}
                List<GetRptGamblingIOUResult> _lst = _info.GetRptGamblingIOU(pAgentCodeIn, pBorrower, pFDate, pTDate, pCompNo, pRefNo, pCompLocation, pCompLocationGrp, pCageCodeIn);
                // IQueryable<vwIOUTran> _lst = __wcf.GetVwIOUTranByCageByFilter(pAllLevelAgentCodeIn, pStatus, pFDate, pTDate, pCompNo, pRefNo, pLineGrp, pIOUType);
                _lst = _lst.OrderByDescending(q => q.wCurDateTime).ToList();

                //if (!__isMacauTime && _lst.Count() > 0) {
                //    pFDate = ((DateTime)pFDate).AddHours(-8).AddHours(__timeZoneDiff);
                //    ((DateTime)pFDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)pFDate)) ? 1 : 0);
                //    pTDate = ((DateTime)pTDate).AddHours(-8).AddHours(__timeZoneDiff);
                //    ((DateTime)pTDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)pTDate)) ? 1 : 0);
                //    foreach (GetRptIOUTranByCageByFilterResult _rec in _lst) {
                //        if (_rec.wCurDateTime != null) {
                //            _rec.wCurDateTime = _rec.wCurDateTime.AddHours(-8).AddHours(__timeZoneDiff);
                //            _rec.wCurDateTime.AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime(_rec.wCurDateTime)) ? 1 : 0);
                //        }
                //        if (_rec.wOrgDate != null) {
                //            _rec.wOrgDate = ((DateTime)_rec.wOrgDate).AddHours(-8).AddHours(__timeZoneDiff);
                //            ((DateTime)_rec.wOrgDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wOrgDate)) ? 1 : 0);
                //        }
                //    }
                //}

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //貸款報表
                _ws.Cells["A1"].Value += ("(" + pCompaniesStr + ")");
                //_ws.Cells["B4"].Value = pAgentCName;
                //if (_ws.Cells["B4"].Value.ToString() == "")
                //    _ws.Cells["B4"].Value = Lang.global_txtAll;
                _ws.Cells["P2"].Value = __compMainName;
                _ws.Cells["P3"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["B2"].Value = Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATEMINUTE));
                int _startRow = 5;

                if (_lst.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();

                    foreach (var item in _lst) {
                        _ws.Cells["A" + _rowNumStr].Value = item.wCageCName;
                        _ws.Cells["B" + _rowNumStr].Value = item.wAgentCode_Display;
                        _ws.Cells["C" + _rowNumStr].Value = item.wAgentCName;
                        _ws.Cells["D" + _rowNumStr].Value = item.wBorrower;
                        _ws.Cells["E" + _rowNumStr].Value = item.wCurDateTime.ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["F" + _rowNumStr].Value = item.wRefNo;
                        _ws.Cells["G" + _rowNumStr].Value = item.wTranType;
                        _ws.Cells["H" + _rowNumStr].Value = item.wAmountHKD / 10000;
                        _ws.Cells["I" + _rowNumStr].Value = item.wRoveRefNo;
                        _ws.Cells["J" + _rowNumStr].Value = item.wRoveUserName;
                        _ws.Cells["K" + _rowNumStr].Value = (item.wReturnDate == null) ? "" : ((DateTime)item.wReturnDate).ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["L" + _rowNumStr].Value = (item.wReturnRefNo == null) ? "" : item.wReturnRefNo;
                        _ws.Cells["M" + _rowNumStr].Value = (item.wReturnTranType == null) ? "" : item.wReturnTranType;
                        _ws.Cells["N" + _rowNumStr].Value = (item.wReturnAmount == null) ? null : (item.wReturnAmount / 10000 * -1);
                        _ws.Cells["O" + _rowNumStr].Value = (item.wReturnRoveRefNo == null) ? "" : item.wReturnRoveRefNo;
                        _ws.Cells["P" + _rowNumStr].Value = item.wReturnRoveUserName;
                        _ws.Cells["Q" + _rowNumStr].Value = item.wUserName;
                        _ws.Cells["R" + _rowNumStr].Value = (item.wReturnUserName == null) ? "" : item.wReturnUserName;

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }
                // *wcf end*/
                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
