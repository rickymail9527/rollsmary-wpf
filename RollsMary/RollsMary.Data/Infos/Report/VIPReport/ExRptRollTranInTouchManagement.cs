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
    ///  ExRptRollTranInTouchManagement
    /// </summary>
    public class ExRptRollTranInTouchManagement : BaseExcelReport, IExcelReport {

        public ExRptRollTranInTouchManagement(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {


            if (__valCollect["pFDate"] is string) pFDate = string.IsNullOrEmpty(__valCollect["pFDate"]) ? null : Utils.StringToDateTime(Convert.ToDateTime(__valCollect["pFDate"]).ToString(ConstantString.STR_DATE));
            if (__valCollect["pTDate"] is string) pTDate = string.IsNullOrEmpty(__valCollect["pTDate"]) ? null : Utils.StringToDateTime(Convert.ToDateTime(__valCollect["pTDate"]).ToString(ConstantString.STR_DATETIME));

            if (__valCollect["pTeamRID"] is string) pTeamRid = Convert.ToInt64(__valCollect["pTeamRID"].ToString());
            if (__valCollect["pCompanies"] is string) int.TryParse(__valCollect["pCompanies"].ToString(), out pCompNo);
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptRollTranInTouchManagement.xlsx";
            ReportInfo _info = new ReportInfo();
            try {
                //*wcf start
                List<GetRptVIPRollTranInTouchManagementResult> _lst = new List<GetRptVIPRollTranInTouchManagementResult>();
                _lst = _info.GetRptVIPRollTranInTouchManagement(pFDate, pTDate, pTeamRid, pLocation, pCompNo).ToList<GetRptVIPRollTranInTouchManagementResult>();

                if (pCompNo == 0)
                    pCompaniesStr = Lang.typeCompAll;
                else {
                    string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                    if (_companiesStr != null) {
                        pCompaniesStr = _companiesStr;
                    }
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

                        _ws.Cells["M" + _rowNumStr].Value = item.wInTouchStatus.ToString() == "N" ? "" : (string.IsNullOrEmpty(item.wInTouchStatus.ToString()) ? " - " : RollTranInTouchStatusLst.Options.Where(a => a.Key == item.wInTouchStatus.ToString()).Select(a => a.Title).FirstOrDefault());
                        _ws.Cells["N" + _rowNumStr].Value = item.wInTouchStatus.ToString() == "N" ? "" : (string.IsNullOrEmpty(item.wInTouchIdentity) ? " - " : item.wInTouchIdentity);
                        _ws.Cells["O" + _rowNumStr].Value = item.wInTouchStatus.ToString() == "N" ? "" : (string.IsNullOrEmpty(item.wInTouchRemark) ? " - " : item.wInTouchRemark);
                        _ws.Cells["P" + _rowNumStr].Value = item.wInTouchStatus.ToString() == "N" ? "" : (item.wInTouchDT == null ? " - " : item.wInTouchDT.GetValueOrDefault().ToString(ConstantString.STR_DATE));
                        _ws.Cells["Q" + _rowNumStr].Value = item.wInTouchStatus.ToString() == "N" ? "" : (item.wInTouchDT == null ? " - " : item.wInTouchDT.GetValueOrDefault().ToString(ConstantString.STR_DATE_HOURMIN));
                        _ws.Cells["R" + _rowNumStr].Value = item.wInTouchStatus.ToString() == "N" ? "" : (string.IsNullOrEmpty(item.wInTouchStaff) ? " - " : item.wInTouchStaff);

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {

                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
