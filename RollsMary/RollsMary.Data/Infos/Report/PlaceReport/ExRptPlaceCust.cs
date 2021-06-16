using System;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Share;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    public class ExRptPlaceCust : BaseExcelReport, IExcelReport {

        public ExRptPlaceCust(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            DateTime? pDate = null;
            string pLocation = "";
            string pLocationName = "";
            string pCurrCode = "HKD";

            //int _sBase = 10000;
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pDate"] is string) pDate = Utils.StringToDateTime(__valCollect["pDate"].ToString());
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pCurrCode"] is string) pCurrCode = __valCollect["pCurrCode"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptPlaceCust.xlsx"; //  Server.MapPath("~/ExcelTemplate/AtRptCustWinLossTemp2.xlsx");
            ReportInfo _info = new ReportInfo();
            try {
                pCompaniesStr = _info.GetRptFnCompaniesStr(pLocation, String.Empty, pCompNo);

                var _lst = _info.GetRptPlaceCust(pLocation, pLocationGrp, pCompNo, pCageCodeIn, pLineGrp, pDate, pCurrCode)
                                                        .OrderByDescending(q => q.wStatus).ThenBy(q => q.wStartTime).ThenBy(q => q.wSort1).ThenBy(q => q.wSort2).ThenBy(q => q.wSort3).ToList();
                if (!__isMacauTime && _lst.Count > 0) {
                    foreach (var _rec in _lst) {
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

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //上下數報表
                _ws.Cells["A1"].Value = __compGroupName + Lang.global_txtPlace + Lang.global_txtCustomer + Lang.txtReport;
                _ws.Cells["E2"].Value = _info.GetCurrencyCode(pLocation);
                _ws.Cells["B2"].Value = pLocationName;

                _ws.Cells["B3"].Value = pCompaniesStr;
                _ws.Cells["B4"].Value = ((pDate == null) ? "" : pDate.Value.ToString(ConstantString.STR_DATE));
                _ws.Cells["K4"].Value = Lang.txtPrintLocation + ":" + __compMainName;
                _ws.Cells["N4"].Value = Lang.txtPrintDate + ":" + __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);

                int _startRow = 6;

                if (_lst.Count > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    char[] _ALChars = "GH".ToCharArray();

                    int _i = 0;
                    foreach (var item in _lst) {
                        _i++;

                        _ws.Cells["A" + _rowNumStr].Value = item.wCompCName;  //場地
                        _ws.Cells["B" + _rowNumStr].Value = item.wAgentCode_Display; //戶口號碼
                        _ws.Cells["C" + _rowNumStr].Value = item.wAgentCName; //代理名稱
                        _ws.Cells["D" + _rowNumStr].Value = AgentAccountTypeLst.Options.Where(w => w.Key == item.wAccountType).Select(s => s.Title).FirstOrDefault() ?? ""; //身份與級別
                        _ws.Cells["E" + _rowNumStr].Value = item.wAgentStaffName; //交易人名稱
                        _ws.Cells["F" + _rowNumStr].Value = item.wBPlayRatio; //佔成 %
                        _ws.Cells["G" + _rowNumStr].Value = item.wCustName; //客人名稱
                        _ws.Cells["H" + _rowNumStr].Value = item.wTableAmt_IPad; //圍數
                        _ws.Cells["I" + _rowNumStr].Value = item.wCapitalRemark ?? ""; //本金備註
                        _ws.Cells["J" + _rowNumStr].Value = item.wLeaveRemark ?? ""; //離枱備註
                        _ws.Cells["K" + _rowNumStr].Value = item.wRemark ?? ""; //備註
                        _ws.Cells["L" + _rowNumStr].Value = item.wCustRemark ?? ""; //客人特徵
                        _ws.Cells["M" + _rowNumStr].Value = (item.wStartTime == null) ? "" : ((DateTime)item.wStartTime).ToString(ConstantString.STR_DATEMINUTE); //開始時間
                        _ws.Cells["N" + _rowNumStr].Value = (item.wEndTime == null) ? "" : ((DateTime)item.wEndTime).ToString(ConstantString.STR_DATEMINUTE); //離枱時間
                        _ws.Cells["O" + _rowNumStr].Value = item.wCurrCode; //貨幣
                        _ws.Cells["P" + _rowNumStr].Value = item.wWinLoss / Utils.AmtBase(); //輸贏數(萬)
                        _ws.Cells["Q" + _rowNumStr].Value = item.wPlayType; //投注方法
                        _ws.Cells["R" + _rowNumStr].Value = item.wRefNoBPlay; //B數編號                                                
                        _ws.Cells["S" + _rowNumStr].Value = item.wBPlayCapLimitAmt / Utils.AmtBase(); //封頂數
                        _ws.Cells["T" + _rowNumStr].Value = RollStatusOptLst.Options.Where(w => w.Key == item.wStatus.ToString()).Select(s => s.Title).FirstOrDefault() ?? ""; //狀態
                        _ws.Cells["U" + _rowNumStr].Value = item.wUpdByCName;

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }

                    int _endRow = _rowNum;
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return ExportExcelStream(__excel);
        }
    }
}