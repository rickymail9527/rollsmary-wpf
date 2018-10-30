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
    /// 56. 貴賓房使用率報表 (rpt link)
    ///Export56RptVIPUsage
    /// </summary>
    public class ExRptVIPUsage : BaseExcelReport, IExcelReport {

        public ExRptVIPUsage(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());

            string _templatePath = __currDirectory + "ExcelTemplate\\RptVIPUsage.xlsx"; //  Server.MapPath("~/ExcelTemplate/RptVIPUsage.xlsx");
            ReportInfo _info = new ReportInfo();
            try {
                List<GetRptVIPUsageResult> _lst = new List<GetRptVIPUsageResult>();

                _lst = _info.GetVIPUsage(pCompNo, pFDate, pTDate, pLineGrp).ToList<GetRptVIPUsageResult>();
                if (!__isMacauTime && _lst.Count() > 0) {
                    foreach (GetRptVIPUsageResult _rec in _lst)
                    {
                        if (_rec.wDate != null) {
                            _rec.wDate = ((DateTime)_rec.wDate).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wDate)) ? 1 : 0);
                        }
                        if (_rec.wStartTime != null) {
                            _rec.wStartTime = ((DateTime)_rec.wStartTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wStartTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wStartTime)) ? 1 : 0);
                        }
                        if (_rec.wEndTime != null) {
                            _rec.wEndTime = ((DateTime)_rec.wEndTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wEndTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wEndTime)) ? 1 : 0);
                        }
                    }
                }

                if (pCompNo == 0)
                    pCompaniesStr = Lang.typeCompAll;
                else {
                    string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                    if (_companiesStr != null) {
                        pCompaniesStr = _companiesStr;
                        //if (__wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).Any())
                        // pCompaniesStr = string.Join(",", __wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).Select(q => q.wCName).ToArray<string>());
                    }
                }
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //貴賓房使用率報表
                _ws.Cells["A1"].Value = __compGroupName + Lang.typeRVIPUSAGERPT_Report;
                _ws.Cells["B2"].Value = pCompaniesStr;
                _ws.Cells["B3"].Value = Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATE));
                _ws.Cells["E3"].Value = Lang.txtPrintDate + ": " + __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ") + " (" + __compMainName + ")";
                int _startRow = 5;

                if (_lst.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();

                    int _i = 0;
                    foreach (var item in _lst) {
                        _i++;

                        _ws.Cells["A" + _rowNumStr].Value = item.wCompName;
                        _ws.Cells["B" + _rowNumStr].Value = item.wTableName;
                        _ws.Cells["C" + _rowNumStr].Value = item.wAgentCode_Display;
                        _ws.Cells["D" + _rowNumStr].Value = (item.wDate == null) ? "" : ((DateTime)item.wDate).ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["E" + _rowNumStr].Value = (item.wStartTime == null) ? "" : ((DateTime)item.wStartTime).ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["F" + _rowNumStr].Value = (item.wEndTime == null) ? "" : ((DateTime)item.wEndTime).ToString(ConstantString.STR_DATEMINUTE);

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                }
                else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }
                return ExportExcelStream(__excel);
            }
            catch (Exception ex) {
                //  Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;
        }
    }
}