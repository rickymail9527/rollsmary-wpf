using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.Report_SUNERPDataContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using System.Text.RegularExpressions;



namespace RollsMary.Data.Infos.Report {

    public class ExRptPitTranRequestApi : BaseExcelReport, IExcelReport {

        public ExRptPitTranRequestApi(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            string pLocation = "";
            string pLocationName = "";
            string pUsrId = "";
            string pUsrCName = "";
            bool pShowUsrId = true;
            char _pStatus = ' ';
            string pAgentCodeIn = "";

            if (__valCollect["pCompanies"] is string) int.TryParse(__valCollect["pCompanies"].ToString(), out pCompNo);
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            //if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            //if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            //if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pTranType"] is string) pTranType = __valCollect["pTranType"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptPitTranRequestApi.xlsx"; //  Server.MapPath("~/ExcelTemplate/AtRptCustWinLossTemp2.xlsx");
            ReportInfo _info = new ReportInfo();
            try {
                //wcf start
                var rpt = new ReportInfo();

                List<GetRptPitTranRequestApiResult> _allLst = rpt.GetRptPitTranRequestApi(pFDate, pTDate, pTranType, pCompNo, pCageCodeIn, pAgentCodeIn);
                if (!__isMacauTime) {
                    pFDate = ((DateTime)pFDate).AddHours(-8).AddHours(__timeZoneDiff);
                    ((DateTime)pFDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)pFDate)) ? 1 : 0);
                    pTDate = ((DateTime)pTDate).AddHours(-8).AddHours(__timeZoneDiff);
                    ((DateTime)pTDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)pTDate)) ? 1 : 0);
                }
                //}

                if (pCompNo == 0)
                    pCompaniesStr = Lang.typeCompAll;
                //else if (__wcf.GetMCompany().Where(q => (q.wCompNo == pCompNo) && q.wStatus == "A" && (pLocation == "" || q.wLocation == pLocation)).Any())
                //    pCompaniesStr = string.Join(",", __wcf.GetMCompany().Where(q => (q.wCompNo == pCompNo) && (pLocation == "" || q.wLocation == pLocation)).Select(q => q.wCName).ToArray<string>());
                else {
                    pCompaniesStr = rpt.GetRptFnCompaniesStr(pLocation, String.Empty, pCompNo);
                }

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //埸面接觸報表
                //_ws.Cells["B2"].Value = pLocationName;
                ////_tempWS.Cells["F2"].Value = __wcf.GetCurrCode(pLocation);
                //_ws.Cells["E2"].Value = pCompaniesStr;
                //_ws.Cells["K2"].Value = (pFDate == null && pTDate == null) ? Lang.global_txtAll : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE) + " " + Lang.global_txtTo + " " + (pTDate == null ? string.Empty : pTDate.Value.ToString(ConstantString.STR_DATEMINUTE));
                //_ws.Cells["T2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                //_ws.Cells["T3"].Value = __compMainName;
                _ws.Cells["B2"].Value = (pAgentCode != "") ? pAgentCode : Lang.global_txtAll;
                _ws.Cells["E2"].Value = pCompaniesStr;
                _ws.Cells["B3"].Value = (pFDate == null && pTDate == null) ? Lang.global_txtAll : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE) + " " + Lang.global_txtTo + " " + pTDate.Value.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["M4"].Value = __compMainName;
                _ws.Cells["M5"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);


                int _StartRowNum = 7;


                int _startRowNum = _StartRowNum;

                List<int> _subSumRowList = new List<int>();

                if (_allLst.Count > 0) {


                    foreach (var item in _allLst) {
                        // Settle
                        _ws.Cells["A" + _startRowNum].Value = item.CageCName; 
                        //_ws.Cells["B" + _startRowNum].Value = (item.CheckInDT == null) ? "" : item.CheckInDT.Value.ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["B" + _startRowNum].Value = (item.CrtTimeStamp == null) ? "" : item.CrtTimeStamp.Value.ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["C" + _startRowNum].Value = (item.AppointmentDT == null) ? "" : item.AppointmentDT.Value.ToString(ConstantString.STR_DATEMINUTE);
                       
                        _ws.Cells["D" + _startRowNum].Value = item.AgentCode_Display;
                        _ws.Cells["E" + _startRowNum].Value = item.AgentCName;
                        _ws.Cells["F" + _startRowNum].Value = item.AuthAgentCName;
                        _ws.Cells["G" + _startRowNum].Value = item.TranTypeTitle;
                        _ws.Cells["H" + _startRowNum].Value = item.RoomCName;
                        _ws.Cells["I" + _startRowNum].Value = item.CurrCodeTitle;
                        _ws.Cells["J" + _startRowNum].Value = item.Amt;
                        _ws.Cells["K" + _startRowNum].Value = item.RecStatusTitle;
                        _ws.Cells["L" + _startRowNum].Value = item.CancelReason;                      
                        _ws.Cells["M" + _startRowNum].Value = (item.SyncDT == null) ? "" : item.SyncDT.Value.ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["N" + _startRowNum].Value = item.UpdByCName;

                        _startRowNum++;
                    }

                } else {
                    _ws.Cells["A" + _startRowNum.ToString()].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
                // end wcf*/
            } catch (Exception ex) {
                //  Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }

        private string GetLogType(string item) {
            if (string.IsNullOrEmpty(item)) {
                return "";
            }

            string rtnStr = string.Empty;
            List<string> strs = Regex.Split(item, ",").ToList();
            foreach (var value in strs) {
                if (!string.IsNullOrEmpty(value)) {
                    rtnStr = rtnStr + (string)new Share.Helper.Converters.OptionConverter().Convert(value, null, Share.Global.OptionLst.CustWinLossLogTypeOptLst.Options, null) + ", ";
                }

            }

            return rtnStr;
        }

        private bool IsLogTypeExists(string operationType, string item) {
            bool rtn = false;
            int _logTyp = 0;

            if (string.IsNullOrEmpty(operationType) || !int.TryParse(item, out _logTyp)) {
                return false;
            }

            List<string> strs = Regex.Split(operationType, ",").ToList();
            List<int> LogTypeList = strs.Where(r => int.TryParse(r, out _logTyp)).Select(s => Convert.ToInt32(s)).ToList();
            rtn = LogTypeList.Contains(Convert.ToInt32(item));

            return rtn;
        }

    }
}