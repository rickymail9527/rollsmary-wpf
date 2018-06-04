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

            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();

            //if (__valCollect["pVIP"] is string)
            //    Int32.TryParse(__valCollect["pVIP"].ToString(), out _VIP);
            //if (__valCollect["pVVIP"] is string)
            //    Int32.TryParse(__valCollect["pVVIP"].ToString(), out _VVIP);

            //if (pMemberType.Equals(VIPInOutType.ALL.ToString()) || pMemberType.Equals(VIPInOutType.VIP.ToString())) {
            //    pVIP = 1;
            //}

            //if (pMemberType.Equals(VIPInOutType.ALL.ToString()) || pMemberType.Equals(VIPInOutType.VVIP.ToString())) {
            //    pVVIP = 1;
            //}

            //if (__valCollect["pHolder"] is string)
            //    if (__valCollect["pHolder"].ToString().Equals(ConstantString.CHECKBOXVALUE_Y)) _holder = 1;

            string _templatePath = __currDirectory + "ExcelTemplate\\RptVIPInOutTime.xlsx";
            ReportInfo _info = new ReportInfo();
            try {
                //*wcf start
                List<GetRptVIPInOutTimeResult> _lst = new List<GetRptVIPInOutTimeResult>();

                //_lst = _info.GetVIPInOutTime(0, "", "1000028669", null, null, 1, 1, 1).ToList<GetRptVIPInOutTimeResult>();
                _lst = _info.GetVIPInOutTime(pFDate, pTDate, pAgentCodeIn, pCompNo).ToList<GetRptVIPInOutTimeResult>();
                if (!__isMacauTime && _lst.Count() > 0) {
                    foreach (GetRptVIPInOutTimeResult _rec in _lst) {
                        if (_rec.wInDateTime != null) {
                            _rec.wInDateTime = ((DateTime)_rec.wInDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wInDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wInDateTime)) ? 1 : 0);
                        }
                        if (_rec.wOutDateTime != null) {
                            _rec.wOutDateTime = ((DateTime)_rec.wOutDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wOutDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wOutDateTime)) ? 1 : 0);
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

                        _ws.Cells["A" + _rowNumStr].Value = (item.wInDateTime == null) ? "" : ((DateTime)item.wInDateTime).ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["B" + _rowNumStr].Value = item.wAgentCode_Display;
                        _ws.Cells["C" + _rowNumStr].Value = item.wAgentCode;
                        _ws.Cells["D" + _rowNumStr].Value = item.wAgentCode_Old;
                        _ws.Cells["E" + _rowNumStr].Value = item.wAgentCName;
                        _ws.Cells["F" + _rowNumStr].Value = item.wMDBossCName;

                        _ws.Cells["G" + _rowNumStr].Value = Share.Global.OptionLst.AgentIdentityDtlV2Lst.Options.Where(s => s.Key == item.wAgentIdentity).Select(s => s.Title).FirstOrDefault() ?? "";
                        _ws.Cells["H" + _rowNumStr].Value = item.wAccountType;
                        _ws.Cells["I" + _rowNumStr].Value = item.wCompCName;

                        _ws.Cells["J" + _rowNumStr].Value = item.wCurrCode;
                        _ws.Cells["K" + _rowNumStr].Value = (item.wRollingKey == null) ? "" : ((decimal)item.wRollingKey / 10000).ToString(ConstantString.STR_AMT_FORMAT_TWO);
                        _ws.Cells["L" + _rowNumStr].Value = (item.wCustWinLoss == null) ? 0 : ((decimal)item.wCustWinLoss / 10000);

                        _ws.Cells["M" + _rowNumStr].Value = item.wFollowBy;
                        _ws.Cells["N" + _rowNumStr].Value = item.wFollowByEName;//OP#17491 跟進組別/人員 - 英文名 : mUsr 中的 wName 來串成
                        _ws.Cells["O" + _rowNumStr].Value = item.wIsCapital == "Y" ? "是" : "否";
                        _ws.Cells["P" + _rowNumStr].Value = item.wIsDenyContact == "Y" ? "是" : "否";
                        _ws.Cells["Q" + _rowNumStr].Value = (item.wOutDateTime == null) ? "" : ((DateTime)item.wOutDateTime).ToString(ConstantString.STR_DATEMINUTE);

                        _ws.Cells["R" + _rowNumStr].Value = item.wPlayType;
                        _ws.Cells["S" + _rowNumStr].Value = item.wShowType;
                        _ws.Cells["T" + _rowNumStr].Value = item.RowID + " ";//OP#17491 RowId : 芝該記錄的transaction rowid (for VIP同事做數據分析用)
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