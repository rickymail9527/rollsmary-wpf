using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    ///  凍M歸還報表
    ///  Export44RptIOUPenaltySettle
    /// </summary>
    public class ExRptFollower : BaseExcelReport, IExcelReport {

        public ExRptFollower(NameValueCollection valCollect) {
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
            if (__valCollect["pReject"] is string) pReject = __valCollect["pReject"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pShowUsrId"] is string) pShowUsrId = __valCollect["pShowUsrId"].ToString() == "Y" ? true : false;

            string _templatePath = __currDirectory + "ExcelTemplate\\RptFollower.xlsx"; //Server.MapPath("~/ExcelTemplate/RptIOUPenaltySettle.xlsx");

            try {
                //wcf start
                var rpt = new ReportInfo();
                List<GetRptFollowerResult> _allLst = rpt.GetRptFollower(pLocation, pLocationGrp, pCompNo, pFDate, pTDate, pAgentCodeIn, pUsrId, pUsrCName, pReject, pLineGrp);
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
                _ws.Cells["H2"].Value = (pFDate == null && pTDate == null) ? Lang.global_txtAll : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE) + " " + Lang.global_txtTo + " " + pTDate.Value.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["P2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["P3"].Value = __compMainName;

                int _StartRowNum = 7;
                //long? _penaltyRID = null;

                int _startRowNum = _StartRowNum;

                List<int> _subSumRowList = new List<int>();
                if (_allLst.Count > 0) {
                    string _tmpOperateRefNo = "";
                    long _tmpOperateRowID = 0;
                    string _tmpRollTranRowID = "";
                    DateTime _tmpRealStartDateTime = DateTime.MinValue;
                    int _seqNo = 0;

                    foreach (var item in _allLst) {
                        // Settle
                        _ws.Cells["A" + _startRowNum].Value = item.wAgentCode_Display;
                        _ws.Cells["B" + _startRowNum].Value = item.wAgentCName;
                        _ws.Cells["C" + _startRowNum].Value = item.wCompCName;
                        _ws.Cells["D" + _startRowNum].Value = item.wAgentStaffName;
                        _ws.Cells["E" + _startRowNum].Value = item.wCustName;
                        _ws.Cells["F" + _startRowNum].Value = item.wRefNoBPlay;
                        _ws.Cells["G" + _startRowNum].Value = item.wBPlayRatio;
                        _ws.Cells["H" + _startRowNum].Value = item.wCapitalRemark;
                        _ws.Cells["I" + _startRowNum].Value = item.wLeaveRemark;
                        _ws.Cells["J" + _startRowNum].Value = item.wRealStartTime;
                        _ws.Cells["K" + _startRowNum].Value = item.wRealEndTime;
                        //_ws.Cells["L" + _startRowNum].Value = item.wPlayType;
                        _ws.Cells["L" + _startRowNum].Value = new Share.Helper.Converters.StatusToStrConverter().Convert(item.wPlayType, null, Share.Global.OptionLst.PlayTypeLst.Options, null);
                        _ws.Cells["M" + _startRowNum].Value = item.wWinLoss;
                        _ws.Cells["N" + _startRowNum].Value = item.wGameSite;
                        _ws.Cells["O" + _startRowNum].Value = item.wIntroducer;
                        _ws.Cells["P" + _startRowNum].Value = item.wOperateRefNo;
                        _ws.Cells["Q" + _startRowNum].Value = item.wUsrId;
                        _ws.Cells["R" + _startRowNum].Value = item.wUsrCName;
                        if (_tmpOperateRefNo != item.wOperateRefNo || _tmpOperateRowID != item.wOperateRowID ||
                            _tmpRollTranRowID != item.wRollTranNo || _tmpRealStartDateTime != item.wRealStartTime) {
                            _tmpOperateRefNo = item.wOperateRefNo;
                            _tmpOperateRowID = item.wOperateRowID;
                            _tmpRollTranRowID = item.wRollTranNo;
                            _tmpRealStartDateTime = item.wRealStartTime ?? DateTime.MinValue;
                            _seqNo = 1;
                        } else {
                            _seqNo++;
                        }

                        _ws.Cells["S" + _startRowNum].Value = (item.wStartDt == DateTime.MinValue ? "" : _seqNo.ToString());
                        _ws.Cells["T" + _startRowNum].Value = new Share.Helper.Converters.StatusToStrConverter().Convert(item.wStatus, null, Share.Global.OptionLst.FollowerStatusOptLst.Options, null);//item.wStatus;
                        _ws.Cells["U" + _startRowNum].Value = (item.wStartDt <= DateTime.MinValue) ? "" : item.wStartDt.ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["V" + _startRowNum].Value = item.wEndDt;
                        _ws.Cells["W" + _startRowNum].Value = item.wRemark;
                        _ws.Cells["X" + _startRowNum].Value = pShowUsrId ? item.wAuthUsrId : item.wAuthBy.ToString();
                        _ws.Cells["Y" + _startRowNum].Value = item.wUpdDt;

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