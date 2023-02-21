using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 見客記錄報表
    ///  ExRptRollTranInTouch
    /// </summary>
    public class ExRptRollTranInTouch : BaseExcelReport, IExcelReport {

        public ExRptRollTranInTouch(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pFromDate"] is string) pFDate = string.IsNullOrEmpty(__valCollect["pFromDate"]) ? null : Utils.StringToDateTime(Convert.ToDateTime(__valCollect["pFromDate"]).ToString(ConstantString.STR_DATE));
            if (__valCollect["pToDate"] is string) pTDate = string.IsNullOrEmpty(__valCollect["pToDate"]) ? null : Utils.StringToDateTime(Convert.ToDateTime(__valCollect["pToDate"]).ToString(ConstantString.STR_DATE));
            if (__valCollect["pStatus"] is string) pStatus = __valCollect["pStatus"].ToString();


            string _templatePath = __currDirectory + "ExcelTemplate\\RptRollTranInTouch.xlsx";
            ReportInfo _info = new ReportInfo();
            try {
                //*wcf start
                List<GetRptVIPRollTranInTouchResult> _lst = new List<GetRptVIPRollTranInTouchResult>();



                _lst = _info.GetRptVIPRollTranInTouch(pCompNo, pAgentCodeIn, pFDate, pTDate, pStatus).ToList<GetRptVIPRollTranInTouchResult>();

                if (pCompNo == 0)
                    pCompaniesStr = Lang.typeCompAll;
                else {
                    string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                    if (_companiesStr != null) {
                        pCompaniesStr = _companiesStr;
                    }
                    //if (__wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).Any())
                    //pCompaniesStr = string.Join(",", __wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).Select(q => q.wCName).ToArray<string>());
                }

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];


                string YearMth = "";
                YearMth = pFDate == null ? DateTime.Now.Year.ToString() + DateTime.Now.ToString("MM") : pFDate.GetValueOrDefault().Year.ToString() + pFDate.GetValueOrDefault().Month.ToString();

                _ws.Cells["C2"].Value = pTDate.GetValueOrDefault().ToString("yyyy-MM-dd");
                _ws.Cells["F2"].Value = pCompaniesStr;
                _ws.Cells["I2"].Value = __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");

                int _startRow = 5;

                if (_lst.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();

                    int _i = 0;
                    foreach (var item in _lst) {
                        _i++;

                        _ws.Cells["A" + _rowNumStr].Value = item.RowID.ToString();
                        _ws.Cells["B" + _rowNumStr].Value = string.IsNullOrEmpty(item.wTranNo) ? " - " : item.wTranNo;
                        _ws.Cells["C" + _rowNumStr].Value = string.IsNullOrEmpty(item.wLocationCName) ? " - " : item.wLocationCName;
                        _ws.Cells["D" + _rowNumStr].Value = string.IsNullOrEmpty(item.wCompCName) ? " - " : item.wCompCName;
                        _ws.Cells["E" + _rowNumStr].Value = string.IsNullOrEmpty(item.wAgentCode_Display) ? " - " : item.wAgentCode_Display;
                        _ws.Cells["F" + _rowNumStr].Value = string.IsNullOrEmpty(item.wAgentCName) ? " - " : item.wAgentCName;
                        _ws.Cells["G" + _rowNumStr].Value = string.IsNullOrEmpty(item.wAgentIdentityType) ? " - " : AgentGamblersOptLst.Options.Where(a => a.Key == item.wAgentIdentityType).Select(a => a.Title).FirstOrDefault();
                        _ws.Cells["H" + _rowNumStr].Value = string.IsNullOrEmpty(item.wProduct) ? " - " : item.wProduct;
                        _ws.Cells["I" + _rowNumStr].Value = string.IsNullOrEmpty(item.wCurrCode) ? " - " : item.wCurrCode;
                        _ws.Cells["J" + _rowNumStr].Value = (item.wRollingKey == null) ? " - " : ((decimal)item.wRollingKey / 10000).ToString(ConstantString.STR_AMT_FORMAT_TWO);
                        _ws.Cells["K" + _rowNumStr].Value = ((decimal)item.wWinLoss / 10000);
                        _ws.Cells["L" + _rowNumStr].Value = item.wInDateTime.GetValueOrDefault().ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["M" + _rowNumStr].Value = string.IsNullOrEmpty(item.wInTouchStatus.ToString()) ? " - " : RollTranInTouchStatusLst.Options.Where(a => a.Key == item.wInTouchStatus.ToString()).Select(a => a.Title).FirstOrDefault();
                        _ws.Cells["N" + _rowNumStr].Value = string.IsNullOrEmpty(item.wInTouchIdentity) ? " - " : item.wInTouchIdentity;
                        _ws.Cells["O" + _rowNumStr].Value = string.IsNullOrEmpty(item.wInTouchRemark) ? " - " : item.wInTouchRemark;
                        _ws.Cells["P" + _rowNumStr].Value = item.wInTouchDT == null ? " - " : item.wInTouchDT.GetValueOrDefault().ToString(ConstantString.STR_DATE);
                        _ws.Cells["Q" + _rowNumStr].Value = item.wInTouchDT == null ? " - " : item.wInTouchDT.GetValueOrDefault().ToString(ConstantString.STR_DATE_HOURMIN);
                        _ws.Cells["R" + _rowNumStr].Value = string.IsNullOrEmpty(item.wInTouchStaff) ? " - " : item.wInTouchStaff;

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                // Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
