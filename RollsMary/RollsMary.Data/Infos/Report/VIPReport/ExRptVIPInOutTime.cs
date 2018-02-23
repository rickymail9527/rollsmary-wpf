using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 52. VIP進出時間報表 (rpt link)
    ///  Export52RptVIPInOutTime
    /// </summary>
    public class ExRptVIPInOutTime : BaseExcelReport, IExcelReport {

        public ExRptVIPInOutTime(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            int _VIP = 0;
            int _VVIP = 0;
            int _holder = 0;
            int pVVIP = 0;
            int pVIP = 0;
            string pMemberType = "";

            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pAgentID"] is string) pAgentCode = __valCollect["pAgentID"].ToString();
            if (__valCollect["pMemberType"] is string) pMemberType = __valCollect["pMemberType"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();

            //if (__valCollect["pVIP"] is string)
            //    Int32.TryParse(__valCollect["pVIP"].ToString(), out _VIP);
            //if (__valCollect["pVVIP"] is string)
            //    Int32.TryParse(__valCollect["pVVIP"].ToString(), out _VVIP);

            if (pMemberType.Equals(VIPInOutType.ALL.ToString()) || pMemberType.Equals(VIPInOutType.VIP.ToString())) {
                pVIP = 1;
            }

            if (pMemberType.Equals(VIPInOutType.ALL.ToString()) || pMemberType.Equals(VIPInOutType.VVIP.ToString())) {
                pVVIP = 1;
            }
            if (__valCollect["pHolder"] is string)
                if (__valCollect["pHolder"].ToString().Equals(ConstantString.CHECKBOXVALUE_Y)) _holder = 1;

            string _templatePath = __currDirectory + "ExcelTemplate\\RptVIPInOutTime.xlsx";
            ReportInfo _info = new ReportInfo();
            try {
                //*wcf start
                List<GetRptVIPInOutTimeResult> _lst = new List<GetRptVIPInOutTimeResult>();

                _lst = _info.GetVIPInOutTime(pCompNo, pLineGrp, pAgentCodeIn, pFDate, pTDate, _VIP, _VVIP, _holder).ToList<GetRptVIPInOutTimeResult>();
                if (!__isMacauTime && _lst.Count() > 0) {
                    foreach (GetRptVIPInOutTimeResult _rec in _lst)
                    {
                        if (_rec.rInDate != null) {
                            _rec.rInDate = ((DateTime)_rec.rInDate).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.rInDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.rInDate)) ? 1 : 0);
                        }
                        if (_rec.rOutDate != null) {
                            _rec.rOutDate = ((DateTime)_rec.rOutDate).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.rOutDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.rOutDate)) ? 1 : 0);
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
                //VIP進出時間報表
                _ws.Cells["A1"].Value = __compGroupName + Lang.typeRVIPINOUTTIMERPT_Report;
                _ws.Cells["B3"].Value = pCompaniesStr;
                _ws.Cells["B2"].Value = Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATE));
                _ws.Cells["E3"].Value = Lang.txtPrintDate + ": " + __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");
                _ws.Cells["E2"].Value = Lang.txtPrintLocation + ": " + __compMainName;
                int _startRow = 5;

                if (_lst.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();

                    int _i = 0;
                    foreach (var item in _lst) {
                        _i++;
                        string _sep = "";
                        string _type = "";

                        if (item.rHolder == 1) {
                            _type += Lang.global_txtAgentTypeShare;
                            _sep = "/";
                        }

                        if (item.rVVIP == 1) {
                            _type += (_sep + Lang.txtVVIP);
                            _sep = "/";
                        }

                        if (item.rVIP == 1) {
                            _type += (_sep + Lang.txtVIP);
                            _sep = "/";
                        }

                        _ws.Cells["A" + _rowNumStr].Value = item.wAgentCode_Display;
                        _ws.Cells["B" + _rowNumStr].Value = item.wCName;
                        _ws.Cells["C" + _rowNumStr].Value = item.wCompName;
                        _ws.Cells["D" + _rowNumStr].Value = _type;
                        _ws.Cells["E" + _rowNumStr].Value = (item.rInDate == null) ? "" : ((DateTime)item.rInDate).ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["F" + _rowNumStr].Value = (item.rOutDate == null) ? "" : ((DateTime)item.rOutDate).ToString(ConstantString.STR_DATEMINUTE);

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
                // Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}