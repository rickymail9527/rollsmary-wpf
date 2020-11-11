using System;
using System.Collections.Generic;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Models.SMS {

    public class SMSWinLossModel {
        public System.Nullable<long> RowID { get; set; }

        public DateTime wDate { get; set; }

        public string wAgentCodeIn { get; set; }

        public string wAgentCode { get; set; }

        public string wAgentCode_Display { get; set; }


        private string __wAgentName;
        public string wAgentName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentName);
            }
            set {
                __wAgentName = value;
            }
        }



        private string __wAgentNickName;
        public string wAgentNickName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentNickName);
            }
            set {
                __wAgentNickName = value;
            }
        }

        public string wAgentWrittenLang { get; set; }

        public string wUpAgentCode_Display { get; set; }


        private string __wUpAgentName;
        public string wUpAgentName {
            get {
                return Utils.GetSMSMaskClientName(__wUpAgentName);
            }
            set {
                __wUpAgentName = value;
            }
        }


        private string __wAgentStaffName;
        public string wAgentStaffName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentStaffName);
            }
            set {
                __wAgentStaffName = value;
            }
        }



        private string __wCustName;
        public string wCustName {
            get {
                return Utils.GetSMSMaskClientName(__wCustName, true);
            }
            set {
                __wCustName = value;
            }
        }

        public System.Nullable<int> wRollCount { get; set; }

        public string wBPlayRefNo { get; set; }

        public string wBPlayAgentPortionStr { get; set; }

        public System.Nullable<decimal> wThisMthRolling { get; set; }

        public System.Nullable<decimal> wCredit { get; set; }

        public System.Nullable<decimal> wOutStanding { get; set; }

        public string wIsShare { get; set; }

        public string wIsHighDeposit { get; set; }

        public string wIsShareMth { get; set; }

        public string wAccountType { get; set; }

        public string wAgentType { get; set; }

        public string wLevelType { get; set; }

        public string wAppliedBy { get; set; }

        public string wIsCageFirst { get; set; }

        public string wIsGrpFirst { get; set; }

        public System.Nullable<int> wThisMonthCageCount { get; set; }

        public System.Nullable<int> wThisMonthGrpCount { get; set; }

        public System.Nullable<decimal> wCapital { get; set; }

        public string wShowType { get; set; }
        public System.Nullable<decimal> wCapitalIOU { get; set; }

        public System.Nullable<long> wBPlayDtlRowID { get; set; }


        public string wCapitalRemark { get; set; }

        public string wLeaveRemark { get; set; }

        public string wCurrCode { get; set; }

        public System.Nullable<decimal> wCustWinLoss { get; set; }

        public string wStatus { get; set; }

        public string wOperateType { get; set; }

        public System.Nullable<System.DateTime> wUpdDt { get; set; }

        public System.Nullable<System.DateTime> wStartTime { get; set; }

        public System.Nullable<System.DateTime> wEndTime { get; set; }

        public System.Nullable<decimal> wWinLoss { get; set; }

        public System.Nullable<decimal> wRolling { get; set; }

        public System.Nullable<int> wDailyClientCount { get; set; }

        public System.Nullable<int> wDailyTtlClientCount { get; set; }

        public System.Nullable<int> wTtlAgentCount { get; set; }

        public System.Nullable<int> wVIPCount { get; set; }

        public System.Nullable<int> wVVIPCount { get; set; }

        public System.Nullable<int> wShareCount { get; set; }

        public System.Nullable<int> wOtherCount { get; set; }

        public System.Nullable<int> wDaysAfterLastCheckIn { get; set; }

        public string wDaysAfterLastCheckInComp { get; set; }

        public DateTime wDaysAfterLastCheckInDate { get; set; }

        public string wCompStaffTel { get; set; }

        public string wUpdBy { get; set; }

        public string wUsrID { get; set; }

        public char wPotentialSMS { get; set; }

        public char wIsShareGame { get; set; }

        public char wIsGambleTableUp { get; set; }

        public decimal wGambleTableUpAmt { get; set; }

        public decimal wPotentialCapitalAmt { get; set; }

        public int wDaysAfterAgentCreated { get; set; }

        public string wCustAgentType { get; set; }

        public bool wIsAddCapital { get; set; }

        public bool wIsPreStatusAddCap { get; set; }

        public string wCustAgentTypeStr {
            get {
                return "<wtxtCustAgentType_" + wCustAgentType + ">";
            }
            set { wCustAgentTypeStr = value; }
        }

        public string wLikeRemark { get; set; }

        public string wCustRemark { get; set; }

        public string wAccountTypeStr {
            get {
                string _agentCount = "";
                if (wShareCount != 0 || wVVIPCount != 0 || wVIPCount != 0 || wOtherCount != 0) {
                    _agentCount = "(";

                    if (wVIPCount != 0) {
                        _agentCount = _agentCount + Lang.txtAgentTypeVIP + "[" + wVIPCount + "],";
                    }

                    if (wVVIPCount != 0) {
                        _agentCount = _agentCount + Lang.txtAgentTypeVVIP + "[" + wVVIPCount + "],";
                    }

                    if (wShareCount != 0) {
                        _agentCount = _agentCount + Lang.global_txtAgentTypeShare + "[" + wShareCount + "],";
                    }

                    if (wOtherCount != 0) {
                        _agentCount = _agentCount + Lang.global_txtAgentTypeOtherClient + "[" + wOtherCount + "],";
                    }

                    //Remove Last Environment.NewLine;
                    _agentCount = _agentCount.Remove(_agentCount.Length - 1);
                    _agentCount = _agentCount + ")";
                }
                return _agentCount;
            }
            set { wAccountTypeStr = value; }
        }

        public string wCapitalStr {
            get {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wCapital), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
            }
            set { wCapitalStr = value; }
        }

        public string wCreditStr {
            get {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wCredit), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
            }
            set { wCreditStr = value; }
        }

        public string wDaysAfterLastCheckInStr {
            get { return wDaysAfterLastCheckIn == null ? "" : ((int)wDaysAfterLastCheckIn).ToString(); }
            set { wDaysAfterLastCheckInStr = value; }
        }

        public string wDaysAfterLastCheckInDateStr {
            get { return wDaysAfterLastCheckInDate == null ? "" : ("(" + wDaysAfterLastCheckInDate.ToString("yyyy-MM-dd") + ")"); }
            set { wDaysAfterLastCheckInDateStr = value; }
        }

        public string wEndTimeStr {
            get {
                if (wEndTime == null)
                    return "";
                return Func.ConvertDateFormat(((DateTime)wEndTime), ConstantString.STR_DATEMINUTE, "Y");
            }
            set { wEndTimeStr = value; }
        }

        public string wStayTimeStr {
            get {
                if (wEndTime == null || wStartTime == null)
                    return "";

                return "\r\n<wtxtStayTime> : " + (((DateTime)wEndTime) - ((DateTime)wStartTime)).TotalHours.ToString(ConstantString.STR_AMT_FORMAT_ONE);
            }
            set { wStayTimeStr = value; }
        }

        public string wAgentIdentity {
            get {
                string _rtn = "";
                string _agentType = "";

                //if (wIsShare == "Y") {
                //    _agentType = _agentType + "," + "<wtxtShare>";
                //}
                //if (wIsHighDeposit == "Y") {
                //    _agentType = _agentType + "," + "<wtxtHighDeposit>";
                //}
                //if (wIsShareMth == "Y") {
                //    _agentType = _agentType + "," + "<wtxtMthInt>";
                //}

                _agentType = string.IsNullOrEmpty(wCustAgentType) ? "" : "<wtxtCustAgentType_" + wCustAgentType + ">";
                if (wIsShare == "Y")
                    _agentType += " (<wtxtShare>)";

                //if (_agentType != "") {
                //    //_agentType = _agentType.Substring(1);
                //    _rtn = "\r\n" + "<wtxtAgentIdentity>" + "：" + _agentType;
                //} else {
                //    _rtn = "";
                //}

                _rtn = "\r\n" + "<wtxtAgentIdentity>" + "：" + _agentType;

                return _rtn;
            }
            set { wAgentIdentity = value; }
        }

        public string wSysIdentity {
            get {
                var _rtnStr = string.IsNullOrEmpty(wAgentType) ? "" : "<wtxtCustAgentType_" + wAgentType + ">";
                return "<wtxtSysIdentity>" + "：" + _rtnStr;
            }
            set { wSysIdentity = value; }
        }


        public string wOperateTypeStr {
            get {
                if (!string.IsNullOrEmpty(wOperateType))
                    return "[" + "<wtxt" + wOperateType + ">" + "]";
                else
                    return "";
            }
            set { wOperateTypeStr = value; }
        }

        public string wOutStandingStr {
            get {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wOutStanding), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
            }
            set { wOutStandingStr = value; }
        }

        public string wRollingStr {
            get {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wRolling), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + wCurrCode;
            }
            set { wRollingStr = value; }
        }

        public string wThisMthRollingStr {
            get {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wThisMthRolling), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + wCurrCode;
            }
            set { wThisMthRollingStr = value; }
        }

        public string wStartTimeStr {
            get {
                if (wStartTime == null)
                    return "";
                return Func.ConvertDateFormat(((DateTime)wStartTime), ConstantString.STR_DATEMINUTE, "Y");
            }
            set { wStayTimeStr = value; }
        }

        public string wWinLossStr {
            get {
                string _upDown = "";
                if (wWinLoss > 0)
                    _upDown = "<wtxtWin>";
                else if (wWinLoss == 0)
                    _upDown = "<wtxtDraw>";
                else
                    _upDown = "<wtxtLoss>";

                return _upDown + Func.FormatAmtWithBillionString(Func.GetValueByBase(wWinLoss), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "");
            }
            set { wWinLossStr = value; }
        }

        public string wAgentCountStr {
            get {
                string _agentCount = "";
                if (wShareCount != 0 || wVVIPCount != 0 || wVIPCount != 0 || wOtherCount != 0) {
                    _agentCount = "(";

                    if (wVIPCount != 0) {
                        _agentCount = _agentCount + Lang.txtAgentTypeVIP + "[" + wVIPCount + "],";
                        //_agentCount = _agentCount + "<wtxtVIP>" + "[" + wVIPCount + "],";
                    }

                    if (wVVIPCount != 0) {
                        _agentCount = _agentCount + Lang.txtAgentTypeVVIP + "[" + wVVIPCount + "],";
                        //_agentCount = _agentCount + "<wtxtVVIP>" + "[" + wVVIPCount + "],";
                    }

                    if (wShareCount != 0) {
                        _agentCount = _agentCount + Lang.global_txtAgentTypeShare + "[" + wShareCount + "],";
                        //_agentCount = _agentCount + "<wtxtShare>" + "[" + wShareCount + "],";
                    }

                    if (wOtherCount != 0) {
                        _agentCount = _agentCount + Lang.global_txtAgentTypeOtherClient + "[" + wOtherCount + "],";
                        //_agentCount = _agentCount + "<wtxtOtherClient>" + "[" + wOtherCount + "],";
                    }

                    //Remove Last Environment.NewLine;
                    _agentCount = _agentCount.Remove(_agentCount.Length - 1);
                    _agentCount = _agentCount + ")";
                }
                return _agentCount;
            }
            set { wAgentCountStr = value; }
        }

        public string wClientDetail {
            get {
                string _rtn = "";

                if (wDataList == null)
                    return _rtn;

                int _i = 1;
                if (wLatestStatus == "O") {
                    //foreach (var _CustWinLossDetail in wDataList) {
                    //    _rtn = _rtn + "\r\n(" + _i + "<wtxtSeqE>" + ") " + "<wtxtCapital>" + "：" + _CustWinLossDetail.wCapitalRemark + (string.IsNullOrEmpty(_CustWinLossDetail.wCapitalRemark) ? "" : " " + _CustWinLossDetail.wCurrCode);
                    //    _i++;
                    //}
                    for (int r = wDataList.Count - 1; r == wDataList.Count - 1; r--) {
                        var _CustWinLossDetail = wDataList[r];
                        _rtn = _rtn + "\r\n場次：" + wDataList.Count + "\r\n<wtxtCapital>" + "：" + _CustWinLossDetail.wCapitalRemark + (string.IsNullOrEmpty(_CustWinLossDetail.wCapitalRemark) ? "" : " " + _CustWinLossDetail.wCurrCode);
                    }
                } else {
                    //foreach (var _winLoss in wDataList) {
                    //    string _upDownDetail = "";
                    //    if (_winLoss.wCustWinLoss > 0)
                    //        _upDownDetail = "<wtxtWin>";
                    //    else if (_winLoss.wCustWinLoss == 0)
                    //        _upDownDetail = "<wtxtDraw>";
                    //    else
                    //        _upDownDetail = "<wtxtLoss>";

                    //    _rtn = _rtn + "\r\n(" + _i + "<wtxtSeqE>" + ") " + "<wtxtCapital>" + "：" + _winLoss.wCapitalRemark + (string.IsNullOrEmpty(_winLoss.wCapitalRemark) ? "" : " " + _winLoss.wCurrCode);
                    //    _rtn = _rtn + "\r\n         " + "<wtxtExitTable>" + "：" + _winLoss.wLeaveRemark + (string.IsNullOrEmpty(_winLoss.wLeaveRemark) ? "" : " " + _winLoss.wCurrCode);
                    //    _rtn = _rtn + "\r\n      " + "<wtxtWinLoss>" + "：" + _upDownDetail + Func.FormatAmtWithBillionString(Func.GetValueByBase(_winLoss.wCustWinLoss), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT_SMSBillion, 'Y').Replace("-", "") + " " + _winLoss.wCurrCode;
                    //    _i++;
                    //}
                    for (int r = wDataList.Count - 1; r == wDataList.Count - 1; r--) {
                        var _winLoss = wDataList[r];
                        string _upDownDetail = "";
                        if (wWinLoss > 0)
                            _upDownDetail = "<wtxtWin>";
                        else if (wWinLoss == 0)
                            _upDownDetail = "<wtxtDraw>";
                        else
                            _upDownDetail = "<wtxtLoss>";
                        _rtn = _rtn + "\r\n場次：" + wDataList.Count + "\r\n<wtxtCapital>" + "：" + _winLoss.wCapitalRemark + (string.IsNullOrEmpty(_winLoss.wCapitalRemark) ? "" : " " + _winLoss.wCurrCode);
                        _rtn = _rtn + "\r\n" + "<wtxtExitTable>" + "：" + _winLoss.wLeaveRemark + (string.IsNullOrEmpty(_winLoss.wLeaveRemark) ? "" : " " + _winLoss.wCurrCode);
                        _rtn = _rtn + "\r\n" + "<wtxtWinLoss>" + "：" + _upDownDetail + Func.FormatAmtWithBillionString(Func.GetValueByBase(wWinLoss), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT_SMSBillion, 'Y').Replace("-", "") + " " + _winLoss.wCurrCode;
                    }
                }

                return _rtn;
            }
            set { wClientDetail = value; }
        }

        public List<SMSWinLossModel> wDataList { get; set; }

        public int wDataListCount {
            get {
                return wDataList.Count;
            }
            set { wDataListCount = value; }
        }

        public string wLatestStatus { get; set; }

        public string wCompCName { get; set; }

        public string wCompEName { get; set; }

        public string wPlayType { get; set; }

        public string wPlayTypeStr {
            get {
                string _playTypeDesc = "";
                if (string.IsNullOrEmpty(wPlayType)) {
                    _playTypeDesc = Lang.emptyString;
                } else if (wPlayType == "LIVE") {
                    _playTypeDesc = Lang.global_txtLive;
                } else if (wPlayType == "LIVE_RM") {
                    _playTypeDesc = Lang.global_txtLive + " (" + Lang.global_txtGunnerMachine + ")";
                } else if (wPlayType == "TEL") {
                    _playTypeDesc = Lang.global_txtTel;
                } else if (wPlayType == "TEL_RM") {
                    _playTypeDesc = Lang.global_txtTel + " (" + Lang.global_txtGunnerMachine + ")";
                }
                return _playTypeDesc;
            }
            set { wPlayType = value; }
        }

        public string wUpdByCName { get; set; }
        public DateTime? wRealEndTime { get; set; }

        public string wSMSRemark { get; set; }

        public char wShowSMSRemark { get; set; }

        public string wSMSRemarkStr {
            get {
                return wShowSMSRemark == 'Y' ? wSMSRemark : "";
            }
            set { wSMSRemarkStr = value; }
        }
        // To determinate it's 'I' (入場) or 'U' (加彩/在場)
        public char wActionType { get; set; }

        public char wPrevStatus { get; set; }

        public string wCustWinLossDiffStr { get; set; }

        public string wCageCName { get; set; }

        public string wCageEName { get; set; }

        public List<SMSAgentFollowModel> wSMSAgentFollowList { get; set; }

        public string wSMSAgentFollowStr {
            get {
                string _rtnStr = "";

                if (wSMSAgentFollowList.Count > 0) {
                    _rtnStr += Environment.NewLine + "跟進組別/人員 : ";

                    foreach (var _af in wSMSAgentFollowList) {
                        if (_af.wIsMainInCharge == 'Y') {
                            _rtnStr += Environment.NewLine + string.Format("{0} - {1} - {2}{3}{4}",
                                "[" + _af.wDeptCName,
                                _af.wTeamName,
                                _af.wCName,
                                (_af.wIsMainInCharge == 'Y' ? " (主)" : ""),
                                "](user://" + _af.wUsrId + ")"
                                );
                        }
                    }

                    _rtnStr += " \r\n";
                }

                return _rtnStr;
            }

            set { wSMSAgentFollowStr = value; }
        }

        public string wCountry { get; set; }
        public string wProvince { get; set; }

        public string wCity { get; set; }
        public string wCounty { get; set; }
        public string wStreet { get; set; }
        public string wAgentIdentityLstStr { get; set; }

        public string wStayArea {
            get {
                string _rtn = "";
                _rtn += "\r\n" + "<wtxtStayArea>" + "：" + wCountry;
                if (wCountry == "中國")
                    _rtn += " " + wProvince + " " + wCity + " " + wCounty;
                return _rtn;
            }
        }

        public List<SMSAgentAuthModel> wSMSAgentAuthLst { get; set; }


        public string wSMSAgentAuthStr {
            get {
                string _rtnStr = "";
                int _count = 0;

                if (wSMSAgentAuthLst.Count > 0) {
                    _rtnStr += Environment.NewLine + "幕後老闆 : ";

                    foreach (var _auth in wSMSAgentAuthLst) {
                        if (_count > 0)
                            _rtnStr += ", ";
                        _rtnStr += _auth.wCName + (string.IsNullOrEmpty(_auth.wNickName) ? "" : " - " + _auth.wNickName);
                        _count++;
                    }
                }

                return _rtnStr;
            }

            set { wSMSAgentAuthStr = value; }
        }

        public string wCRMAgentIdentity { get; set; }
        public string wCRMAgentIdentityStr {
            get {
                //var _rtnStr = string.IsNullOrEmpty(wAgentType) ? "" : "<wtxtCustAgentType_" + wAgentType + ">";
                return "<wtxtSysIdentity>" + "：" + "<wtxtCRMAgentIdentity_" + wCRMAgentIdentity + ">";
            }
            set { wCRMAgentIdentityStr = value; }
        }

        public string wOnSiteUsrId { get; set; }
        public string wOnSiteUsrCName { get; set; }
        public DateTime wOnSiteContactDatetime { get; set; }
        public string wFollowUsrId { get; set; }
        public string wFollowUsrCName { get; set; }
        public DateTime wFollowContactDatetime { get; set; }
        public string wFollowTeam { get; set; }
        public string wOnSiteContactDatetimeStr {
            get {
                if (wOnSiteContactDatetime == null || wOnSiteContactDatetime == DateTime.MinValue)
                    return "";
                return Func.ConvertDateFormat(((DateTime)wOnSiteContactDatetime), ConstantString.STR_DATEMINUTE, "Y");
            }
            set { wOnSiteContactDatetimeStr = value; }
        }
        public string wFollowContactDatetimeStr {
            get {
                if (wFollowContactDatetime == null || wFollowContactDatetime == DateTime.MinValue)
                    return "";
                return Func.ConvertDateFormat(((DateTime)wFollowContactDatetime), ConstantString.STR_DATEMINUTE, "Y");
            }
            set { wFollowContactDatetimeStr = value; }
        }
    }
}
