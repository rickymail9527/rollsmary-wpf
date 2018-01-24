using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 18. 查詢-->IOU狀況查詢->總數表
    /// Export18AtRptIOU2
    /// </summary>
    public class ExRptIOU2 : BaseExcelReport, IExcelReport {

        public ExRptIOU2(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["bCageCodeIn"] is string) bCageCodeIn = __valCollect["bCageCodeIn"].ToString();
            if (__valCollect["pFAgentCode"] is string) pFAgentCode = __valCollect["pFAgentCode"].ToString();
            if (__valCollect["pTAgentCode"] is string) pTAgentCode = __valCollect["pTAgentCode"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());//DateTime.TryParse(__valCollect["pFDate"].ToString(), out pFDate);
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());//DateTime.TryParse(__valCollect["pTDate"].ToString(), out pTDate);
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pSearchType"] is string) pSearchType = __valCollect["pSearchType"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pCompanies"] is string) pCompaniesStr = __valCollect["pCompanies"].ToString();

            string _template3Path = __currDirectory + "ExcelTemplate\\AtRptIOU2Temp.xlsxx";
            try {
                //*wcf start
                ReportInfo _info = new ReportInfo();
                string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo);
                if (_companiesStr != null) {
                    pCompaniesStr = _companiesStr;
                }
                //if (__wcf.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0)).Any()) {
                //    pCompaniesStr = string.Join(",", __wcf.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0)).Select(q => q.wCName).ToArray<string>());
                //}

                List<GetRptIOUTranResult> _lst = _info.GetRptIOUTran("SUM", pCompNo, pCompaniesStr, pFAgentCode, pTAgentCode, pFDate, pTDate, pSearchType, pLineGrp).OrderBy(c => c.rAgentCode).ToList();
                __excel.LoadXlsx(_template3Path, XlsxOptions.None);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //借貸總數表
                _ws.Cells["A1"].Value = __compGroupName + Lang.txtRptIOU2Temp;
                _ws.Cells["B2"].Value = pLineGrp;
                _ws.Cells["B3"].Value = __localDateTimeNow.ToString("yyyy-MM-dd ");
                _ws.Cells["B4"].Value = pCompaniesStr;
                _ws.Cells["D2"].Value += __localDateTimeNow.ToString(ConstantString.STR_DATETIME);
                _ws.Cells["D2"].Value += __compMainName;
                int _row = 6;

                if (_lst.Count > 0) {
                    string _rowId = _row.ToString();

                    ExcelRow _subTotalEr = _ws.Rows[6];
                    ExcelRow _totalEr = _ws.Rows[7];
                    int _i = 1;
                    int _skip = 0;
                    int _take;
                    decimal _tempTotal = 0, _tempOutTotal = 0;
                    string _tranType = String.Empty;
                    string _tranPreType = String.Empty;
                    for (int _j = 0; _j < _lst.Count; _j++) {
                        GetRptIOUTranResult item = _lst[_j];

                        _i = 1;

                        //if (_lst.Count() > 1) _ws.Rows[_row - 1].InsertCopy(1, _ws.Rows[_row - 1]);

                        if (_j < _lst.Count - 1) {
                            _ws.Rows[_row - 1].InsertCopy(1, _ws.Rows[_row - _i]);
                            _ws.Rows[_row - 1].AutoFit();
                        }

                        _ws.Cells["A" + _rowId].Value = item.rAgentCode;
                        _ws.Cells["A" + _rowId].Value = item.rAgentCode_Display;
                        _ws.Cells["B" + _rowId].Value = item.rAgentCName.ToString();
                        _ws.Cells["C" + _rowId].Value = item.rCrdAmt / 10000;
                        _ws.Cells["D" + _rowId].Value = item.rDebAmt / 10000;
                        _ws.Cells["E" + _rowId].Value = item.rAmount / 10000;

                        _row++;
                        _rowId = _row.ToString();

                        if (_j == _lst.Count - 1) {
                            _take = _j - _skip + 1;
                            _ws.Rows[_row - 1].InsertCopy(1, _subTotalEr);
                            _ws.Rows[_row - 1].AutoFit();

                            decimal _tmp1 = _lst.Skip(_skip).Take(_take).Sum(q => q.rAmount / 10000);

                            _ws.Cells["E" + _rowId].Value = String.Format("{0}", _tmp1);
                            _tempTotal += _tmp1;

                            _row++;
                            _rowId = _row.ToString();
                        }
                    }
                }
                else {
                    _ws.Cells["A" + _row.ToString()].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
            }
            catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}