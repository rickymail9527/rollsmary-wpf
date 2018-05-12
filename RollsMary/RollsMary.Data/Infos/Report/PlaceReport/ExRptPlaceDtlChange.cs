using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using System.Text.RegularExpressions;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    ///  場面數修改明細報表
    ///  Export44RptIOUPenaltySettle
    /// </summary>
    public class ExRptPlaceDtlChange : BaseExcelReport, IExcelReport {

        public ExRptPlaceDtlChange(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pAgentName = "";
            string pLocation = "";
            string pLocationName = "";
            string pUsrId = "";
            string pUsrCName = "";
            string pReject = "";
            bool pShowUsrId = true;
            char _pStatus = ' ';
            string pChipType = "";

            if (__valCollect["pCompanies"] is string) int.TryParse(__valCollect["pCompanies"].ToString(), out pCompNo);
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentID"] is string) pAgentCode = __valCollect["pAgentID"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
            //if (__valCollect["pMType"] is string) pMType = __valCollect["pMType"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pUsrId"] is string) pUsrId = __valCollect["pUsrId"].ToString();
            if (__valCollect["pUsrCName"] is string) pUsrCName = __valCollect["pUsrCName"].ToString();
            if (__valCollect["pStatus"] is string) _pStatus = Convert.ToChar(__valCollect["pStatus"]);
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pShowUsrId"] is string) pShowUsrId = __valCollect["pShowUsrId"].ToString() == "Y" ? true : false;
            if (__valCollect["pChipType"] is string) pChipType = __valCollect["pChipType"].ToString();
            if (__valCollect["pPlayType"] is string) pPlayType = __valCollect["pPlayType"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptPlaceDtlChange.xlsx"; //Server.MapPath("~/ExcelTemplate/RptIOUPenaltySettle.xlsx");

            try {
                //wcf start
                var rpt = new ReportInfo();
                List<GetRptPlaceDtlChangeResult> _allLst = rpt.GetRptPlaceDtlChange(pLocation, pLocationGrp, pCompNo, pFDate, pTDate, pAgentCodeIn, pUsrId, pUsrCName, _pStatus, pCageCodeIn, pLineGrp, pPlayType, pChipType);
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

                _ws.Cells["B2"].Value = pLocationName;
                //_tempWS.Cells["F2"].Value = __wcf.GetCurrCode(pLocation);
                _ws.Cells["E2"].Value = pCompaniesStr;
                //_ws.Cells["B4"].Value = (pAgentCode != "") ? pAgentCode : Lang.global_txtAll;
                _ws.Cells["K2"].Value = (pFDate == null && pTDate == null) ? Lang.global_txtAll : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE) + " " + Lang.global_txtTo + " " + (pTDate == null ? string.Empty : pTDate.Value.ToString(ConstantString.STR_DATEMINUTE));
                _ws.Cells["S2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["S3"].Value = __compMainName;

                int _StartRowNum = 6;
                //long? _penaltyRID = null;

                int _startRowNum = _StartRowNum;

                List<int> _subSumRowList = new List<int>();

                if (_allLst.Count > 0) {

                    var _PreLogItem = new GetRptPlaceDtlChangeResult();

                    foreach (var item in _allLst) {
                        if (item.wOrgCustWLTranRID != _PreLogItem.wOrgCustWLTranRID) {
                            _PreLogItem = new GetRptPlaceDtlChangeResult();
                        }
                        // Settle
                        _ws.Cells["A" + _startRowNum].Value = item.wAgentCode_Display;
                        _ws.Cells["B" + _startRowNum].Value = item.wAgentCName;
                        _ws.Cells["C" + _startRowNum].Value = item.wAccountType;
                        _ws.Cells["D" + _startRowNum].Value = item.wAgentStaffName == _PreLogItem.wAgentStaffName ? string.Empty : item.wAgentStaffName;
                        _ws.Cells["E" + _startRowNum].Value = item.wPlayRatio == _PreLogItem.wPlayRatio ? string.Empty : item.wPlayRatio.ToString();
                        _ws.Cells["F" + _startRowNum].Value = item.wCustName == _PreLogItem.wCustName ? string.Empty : item.wCustName;
                        _ws.Cells["G" + _startRowNum].Value = item.wCapitalRemark == _PreLogItem.wCapitalRemark ? string.Empty : item.wCapitalRemark;
                        _ws.Cells["H" + _startRowNum].Value = item.wLeaveRemark == _PreLogItem.wLeaveRemark ? string.Empty : item.wLeaveRemark;
                        _ws.Cells["I" + _startRowNum].Value = item.wRemark == _PreLogItem.wRemark ? string.Empty : item.wRemark;
                        _ws.Cells["J" + _startRowNum].Value = item.wCustRemark == _PreLogItem.wCustRemark ? string.Empty : item.wCustRemark;
                        _ws.Cells["K" + _startRowNum].Value = item.wStartTime == _PreLogItem.wStartTime ? null : item.wStartTime;
                        _ws.Cells["L" + _startRowNum].Value = item.wEndTime == _PreLogItem.wEndTime ? null : item.wEndTime;
                        _ws.Cells["M" + _startRowNum].Value = item.wCurrCode == _PreLogItem.wCurrCode ? string.Empty : item.wCurrCode;
                        _ws.Cells["N" + _startRowNum].Value = item.wWinLoss == _PreLogItem.wWinLoss ? null : (item.wWinLoss / Utils.AmtBase());
                        _ws.Cells["O" + _startRowNum].Value = item.wRollingAmt == _PreLogItem.wRollingAmt ? null : (item.wRollingAmt / Utils.AmtBase());
                        _ws.Cells["P" + _startRowNum].Value = item.wPlayType == _PreLogItem.wPlayType ? string.Empty : new Share.Helper.Converters.OptionConverter().Convert(item.wPlayType, null, Share.Global.OptionLst.PlayTypeLst.Options, null);
                        _ws.Cells["Q" + _startRowNum].Value = item.wRefNoBPlay == _PreLogItem.wRefNoBPlay ? string.Empty : item.wRefNoBPlay;
                        _ws.Cells["R" + _startRowNum].Value = item.wTopAmt == _PreLogItem.wTopAmt ? null : (item.wTopAmt / Utils.AmtBase());
                        _ws.Cells["S" + _startRowNum].Value = item.wUpdBy == _PreLogItem.wUpdBy ? string.Empty : (pShowUsrId ? item.wUpdByUsrId : item.wUpdByCName);
                        _ws.Cells["T" + _startRowNum].Value = item.wUpdDt;

                        _startRowNum++;

                        _PreLogItem = item;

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