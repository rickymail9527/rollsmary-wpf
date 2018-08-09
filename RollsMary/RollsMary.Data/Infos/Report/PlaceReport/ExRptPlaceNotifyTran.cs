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
    ///  凍M歸還報表
    ///  Export44RptIOUPenaltySettle
    /// </summary>
    public class ExRptPlaceNotifyTran : BaseExcelReport, IExcelReport {

        public ExRptPlaceNotifyTran(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pAgentName = "";
            string pLocation = "";
            string pLocationName = "";
            char pShowConfirmed = 'N';
            bool pShowUsrId = true;

            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentID"] is string) pAgentCode = __valCollect["pAgentID"].ToString();
            //if (__valCollect["pMType"] is string) pMType = __valCollect["pMType"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pShowConfirmed"] is char) pShowConfirmed = __valCollect["pShowConfirmed"].First();
            if (__valCollect["pShowUsrId"] is string) pShowUsrId = __valCollect["pShowUsrId"].ToString() == "Y" ? true : false;

            string _templatePath = __currDirectory + "ExcelTemplate\\RptPlaceNotifyTran.xlsx"; //Server.MapPath("~/ExcelTemplate/RptIOUPenaltySettle.xlsx");

            try {
                //wcf start
                var rpt = new ReportInfo();
                List<GetRptPlaceNotifyTranResult> _allLst = rpt.GetRptPlaceNotifyTran(pCompNo, pAgentCodeIn, pFDate, pTDate, pShowConfirmed, pLineGrp);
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
                //凍M歸還報表
                _ws.Cells["B2"].Value = pLocationName;
                //_tempWS.Cells["F2"].Value = __wcf.GetCurrCode(pLocation);
                _ws.Cells["E2"].Value = pCompaniesStr;
                //_ws.Cells["B4"].Value = (pAgentCode != "") ? pAgentCode : Lang.global_txtAll;
                _ws.Cells["B3"].Value = (pFDate == null && pTDate == null) ? Lang.global_txtAll : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE) + " " + Lang.global_txtTo + " " + pTDate.Value.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["H2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["H3"].Value = __compMainName;

                int _StartRowNum = 7;
                //long? _penaltyRID = null;

                int _startRowNum = _StartRowNum;

                List<int> _subSumRowList = new List<int>();
                if (_allLst.Count > 0) {
                    foreach (var item in _allLst) {
                        // Settle
                        _ws.Cells["A" + _startRowNum].Value = item.wInDateTime;
                        _ws.Cells["B" + _startRowNum].Value = item.wCompCName;
                        _ws.Cells["C" + _startRowNum].Value = item.wAgentCode_Display;
                        _ws.Cells["D" + _startRowNum].Value = item.wCName;
                        _ws.Cells["E" + _startRowNum].Value = item.wAmount / 10000;
                        _ws.Cells["F" + _startRowNum].Value = item.wMarketResponseStaff;
                        _ws.Cells["G" + _startRowNum].Value = "";
                        _ws.Cells["H" + _startRowNum].Value = pShowUsrId ? item.wUsrId : item.wConfirmedCName;
                        _ws.Cells["I" + _startRowNum].Value = item.wConfirmDt;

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
    }
}