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
    /// 54.戶口留檯時間報表
    ///  Export54CustStayInfo
    /// </summary>
    public class ExRptCustStayInfo : BaseExcelReport, IExcelReport {

        public ExRptCustStayInfo(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentID"] is string) pAgentCode = __valCollect["pAgentID"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());

            string _templatePath = __currDirectory + "ExcelTemplate\\RptCustStayInfo.xlsx"; //Server.MapPath("~/ExcelTemplate/RptCustStayInfo.xlsx");
            ReportInfo _info = new ReportInfo();
            try {
                //*wcf start

                List<GetRptCustStayInfoResult> _lst = new List<GetRptCustStayInfoResult>();

                _lst = _info.GetCustStayInfoList(pCompNo, pLineGrp, pAgentCodeIn, pFDate, pTDate).ToList<GetRptCustStayInfoResult>();
                if (!__isMacauTime && _lst.Count() > 0) {
                    foreach (GetRptCustStayInfoResult _rec in _lst)
                    {
                        if (_rec.wRealStartTime != null) {
                            _rec.wRealStartTime = ((DateTime)_rec.wRealStartTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wRealStartTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wRealStartTime)) ? 1 : 0);
                        }
                        if (_rec.wRealEndTime != null) {
                            _rec.wRealEndTime = ((DateTime)_rec.wRealEndTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wRealEndTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wRealEndTime)) ? 1 : 0);
                        }
                    }
                }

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
                //戶口留檯時間報表
                _ws.Cells["A1"].Value = __compGroupName + Lang.typeCUSTSTAYINFORPT_ReportGrp;
                _ws.Cells["B3"].Value = pCompaniesStr;
                _ws.Cells["B4"].Value = (pAgentCode != "") ? pAgentCode : Lang.global_txtAll;
                _ws.Cells["B2"].Value = Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATE));
                _ws.Cells["F3"].Value = Lang.txtPrintDate + ": " + __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");
                _ws.Cells["F4"].Value = Lang.txtPrintLocation + ": " + __compMainName;
                int _startRow = 6;

                if (_lst.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();

                    int _i = 0;
                    foreach (var item in _lst) {
                        _i++;

                        _ws.Cells["A" + _rowNumStr].Value = item.wCompName;
                        _ws.Cells["B" + _rowNumStr].Value = item.wTableCName;
                        _ws.Cells["C" + _rowNumStr].Value = item.wAgentCode_Display;
                        _ws.Cells["D" + _rowNumStr].Value = item.wCustName;
                        _ws.Cells["E" + _rowNumStr].Value = (item.wRealStartTime == null) ? "" : ((DateTime)item.wRealStartTime).ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["F" + _rowNumStr].Value = (item.wRealEndTime == null) ? "" : ((DateTime)item.wRealEndTime).ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["G" + _rowNumStr].Value = item.wTotRoll;
                        _ws.Cells["G" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells["G" + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";
                        _ws.Cells["H" + _rowNumStr].Value = item.wNumOfPeople;

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                }
                else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }
                //end wcf*/
                return ExportExcelStream(__excel);
            }
            catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;
        }
    }
}