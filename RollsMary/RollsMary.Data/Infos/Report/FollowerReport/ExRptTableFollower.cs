using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using System.Text.RegularExpressions;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    ///  枱號跟單人報表
    ///  Export44RptIOUPenaltySettle
    /// </summary>
    public class ExRptTableFollower : BaseExcelReport, IExcelReport {

        public ExRptTableFollower(NameValueCollection valCollect) {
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

            string _templatePath = __currDirectory + "ExcelTemplate\\RptTableFollower.xlsx"; //Server.MapPath("~/ExcelTemplate/RptIOUPenaltySettle.xlsx");

            try {
                //wcf start
                var rpt = new ReportInfo();
                List<GetRptTableFollowerResult> _allLst = rpt.GetRptTableFollower(pLocation, pLocationGrp, pCompNo, pFDate, pTDate, pAgentCodeIn, pUsrId, pUsrCName, _pStatus, pCageCodeIn, pLineGrp);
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
                _ws.Cells["K2"].Value = (pFDate == null && pTDate == null) ? Lang.global_txtAll : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE) + " " + Lang.global_txtTo + " " + (pTDate == null ? string.Empty : pTDate.Value.ToString(ConstantString.STR_DATEMINUTE));
                _ws.Cells["T2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["T3"].Value = __compMainName;

                int _StartRowNum = 7;
                //long? _penaltyRID = null;

                int _startRowNum = _StartRowNum;

                List<int> _subSumRowList = new List<int>();

                if (_allLst.Count > 0) {
                    //string _tmpOperateRefNo = "";
                    //long _tmpOperateRowID = 0;
                    string _tmpRollTranRowID = "";
                    DateTime _tmpRealStartDateTime = DateTime.MinValue;
                    int _seqNo = 0;

                    foreach (var item in _allLst) {
                        // Settle
                        _ws.Cells["A" + _startRowNum].Value = item.wAgentCode;
                        _ws.Cells["B" + _startRowNum].Value = item.wCName;
                        _ws.Cells["C" + _startRowNum].Value = item.wCompCName;



                        _ws.Cells["D" + _startRowNum].Value = item.wNickName;
                        if (IsLogTypeExists(item.wOperationType, "16")) {
                            _ws.Cells["D" + _startRowNum].Style.FillPattern.SetSolid(Color.Yellow);
                        }

                        _ws.Cells["E" + _startRowNum].Value = item.wAgentStaffName;
                        if (IsLogTypeExists(item.wOperationType, "5")) {
                            _ws.Cells["E" + _startRowNum].Style.FillPattern.SetSolid(Color.Yellow);
                        }


                        _ws.Cells["F" + _startRowNum].Value = item.wCustName;
                        if (IsLogTypeExists(item.wOperationType, "4")) {
                            _ws.Cells["F" + _startRowNum].Style.FillPattern.SetSolid(Color.Yellow);
                        }

                        _ws.Cells["G" + _startRowNum].Value = item.wRefNoBPlay;
                        _ws.Cells["H" + _startRowNum].Value = item.wBPlayRatio;

                        _ws.Cells["I" + _startRowNum].Value = item.wCustRemark;
                        if (IsLogTypeExists(item.wOperationType, "6")) {
                            _ws.Cells["I" + _startRowNum].Style.FillPattern.SetSolid(Color.Yellow);
                        }

                        _ws.Cells["J" + _startRowNum].Value = item.wLikeRemark;
                        if (IsLogTypeExists(item.wOperationType, "7")) {
                            _ws.Cells["J" + _startRowNum].Style.FillPattern.SetSolid(Color.Yellow);
                        }

                        _ws.Cells["K" + _startRowNum].Value = item.wCapitalRemark;
                        if (IsLogTypeExists(item.wOperationType, "8")) {
                            _ws.Cells["K" + _startRowNum].Style.FillPattern.SetSolid(Color.Yellow);
                        }

                        _ws.Cells["L" + _startRowNum].Value = item.wLeaveRemark;
                        if (IsLogTypeExists(item.wOperationType, "9")) {
                            _ws.Cells["L" + _startRowNum].Style.FillPattern.SetSolid(Color.Yellow);
                        }

                        _ws.Cells["M" + _startRowNum].Value = item.wRealStartTime;
                        _ws.Cells["N" + _startRowNum].Value = item.wRealEndTime;
                        //_ws.Cells["L" + _startRowNum].Value = item.wPlayType;
                        _ws.Cells["O" + _startRowNum].Value = new Share.Helper.Converters.OptionConverter().Convert(item.wPlayType, null, Share.Global.OptionLst.PlayTypeLst.Options, null);
                        if (IsLogTypeExists(item.wOperationType, "11")) {
                            _ws.Cells["O" + _startRowNum].Style.FillPattern.SetSolid(Color.Yellow);
                        }

                        _ws.Cells["P" + _startRowNum].Value = new Share.Helper.Converters.StatusToStrConverter().Convert(item.wOperateType, null, Share.Global.OptionLst.OperateTypeLst.Options, null);
                        if (IsLogTypeExists(item.wOperationType, "10")) {
                            _ws.Cells["P" + _startRowNum].Style.FillPattern.SetSolid(Color.Yellow);
                        }

                        _ws.Cells["Q" + _startRowNum].Value = item.wCustWinLoss;
                        //_ws.Cells["N" + _startRowNum].Value = item.wGameSite;
                        //_ws.Cells["O" + _startRowNum].Value = item.wIntroducer;
                        //_ws.Cells["P" + _startRowNum].Value = item.wOperateRefNo;

                        _ws.Cells["R" + _startRowNum].Value = item.wWinLoss_IPad;
                        if (IsLogTypeExists(item.wOperationType, "20")) {
                            _ws.Cells["R" + _startRowNum].Style.FillPattern.SetSolid(Color.Yellow);
                        }

                        _ws.Cells["S" + _startRowNum].Value = item.wRemark_IPad;
                        if (IsLogTypeExists(item.wOperationType, "23")) {
                            _ws.Cells["S" + _startRowNum].Style.FillPattern.SetSolid(Color.Yellow);
                        }

                        _ws.Cells["T" + _startRowNum].Value = item.wCapitalRemark_IPad;
                        if (IsLogTypeExists(item.wOperationType, "24")) {
                            _ws.Cells["T" + _startRowNum].Style.FillPattern.SetSolid(Color.Yellow);
                        }

                        _ws.Cells["U" + _startRowNum].Value = item.wLeaveRemark_IPad;
                        if (IsLogTypeExists(item.wOperationType, "25")) {
                            _ws.Cells["U" + _startRowNum].Style.FillPattern.SetSolid(Color.Yellow);
                        }

                        _ws.Cells["V" + _startRowNum].Value = new Share.Helper.Converters.StatusToStrConverter().Convert(item.wStatus_IPad, null, Share.Global.OptionLst.RollStatusOptLst.Options, null);
                        if (IsLogTypeExists(item.wOperationType, "21")) {
                            _ws.Cells["V" + _startRowNum].Style.FillPattern.SetSolid(Color.Yellow);
                        }

                        _ws.Cells["W" + _startRowNum].Value = item.wEndTime_IPad;
                        if (IsLogTypeExists(item.wOperationType, "22")) {
                            _ws.Cells["W" + _startRowNum].Style.FillPattern.SetSolid(Color.Yellow);
                        }


                        _ws.Cells["X" + _startRowNum].Value = item.wTableCName;
                        if (IsLogTypeExists(item.wOperationType, "0")) {
                            _ws.Cells["X" + _startRowNum].Style.FillPattern.SetSolid(Color.Yellow);
                        }

                        _ws.Cells["Y" + _startRowNum].Value = item.wSeatID;
                        if (IsLogTypeExists(item.wOperationType, "2")) {
                            _ws.Cells["Y" + _startRowNum].Style.FillPattern.SetSolid(Color.Yellow);
                        }

                        _ws.Cells["Z" + _startRowNum].Value = new Share.Helper.Converters.StatusToStrConverter().Convert(item.wSeatType, null, Share.Global.OptionLst.SeatTypeLst.Options, null);
                        if (IsLogTypeExists(item.wOperationType, "1")) {
                            _ws.Cells["Z" + _startRowNum].Style.FillPattern.SetSolid(Color.Yellow);
                        }

                        _ws.Cells["AA" + _startRowNum].Value = item.wTableFollowUsrId;
                        if (IsLogTypeExists(item.wOperationType, "12") || IsLogTypeExists(item.wOperationType, "13") || IsLogTypeExists(item.wOperationType, "14") || IsLogTypeExists(item.wOperationType, "15")) {
                            _ws.Cells["AA" + _startRowNum].Style.FillPattern.SetSolid(Color.Yellow);
                        }

                        _ws.Cells["AB" + _startRowNum].Value = item.wTableFollowStaff;
                        if (IsLogTypeExists(item.wOperationType, "12") || IsLogTypeExists(item.wOperationType, "13") || IsLogTypeExists(item.wOperationType, "14") || IsLogTypeExists(item.wOperationType, "15")) {
                            _ws.Cells["AB" + _startRowNum].Style.FillPattern.SetSolid(Color.Yellow);
                        }


                        // _ws.Cells["S" + _startRowNum].Value = (item.wTableFollowStartDt == DateTime.MinValue ? "" : _seqNo.ToString());
                        _ws.Cells["AC" + _startRowNum].Value = new Share.Helper.Converters.StatusToStrConverter().Convert(item.wTableFollowStatus, null, Share.Global.OptionLst.FollowerStatusOptLst.Options, null);//item.wStatus;
                        //if (IsLogTypeExists(item.wOperationType, "12") || IsLogTypeExists(item.wOperationType, "13") || IsLogTypeExists(item.wOperationType, "14") || IsLogTypeExists(item.wOperationType, "15")) {
                        //    _ws.Cells["S" + _startRowNum].Style.FillPattern.SetSolid(Color.Yellow);
                        //}

                        _ws.Cells["AD" + _startRowNum].Value = (item.wTableFollowStartDt == null || (item.wTableFollowStartDt <= DateTime.MinValue)) ? null : Convert.ToDateTime(item.wTableFollowStartDt).ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["AE" + _startRowNum].Value = item.wTableFollowEndDt;
                        _ws.Cells["AF" + _startRowNum].Value = item.wRemark;

                        if (_tmpRollTranRowID != item.wRollTranNo || _tmpRealStartDateTime != item.wRealStartTime) {
                            //_tmpOperateRefNo = item.wOperateRefNo;
                            //_tmpOperateRowID = item.wOperateRowID;
                            _tmpRollTranRowID = item.wRollTranNo;
                            _tmpRealStartDateTime = item.wRealStartTime ?? DateTime.MinValue;
                            _seqNo = 1;
                        } else {
                            _seqNo++;
                        }

                        _ws.Cells["AG" + _startRowNum].Value = _seqNo.ToString();

                        _ws.Cells["AH" + _startRowNum].Value = GetLogType(item.wOperationType);



                        _ws.Cells["AI" + _startRowNum].Value = pShowUsrId ? item.wUpdByUsrId : item.wUpdByCName.ToString();
                        _ws.Cells["AJ" + _startRowNum].Value = item.wUpdDt;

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