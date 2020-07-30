using System;
using System.Collections.Generic;
using System.Linq;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Models.SMS {

    public class SMSWinLossTripModel {
        public System.Nullable<long> RowID { get; set; }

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

        public string wAgentStaffName { get; set; }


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
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wCapital), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + wCurrCode;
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
                return "\r\n" + "轉碼數：" + Func.FormatAmtWithBillionString(Func.GetValueByBase(wThisRolling), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + wOrgCurrCode;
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
                if (wDataList.Any(m => !string.IsNullOrEmpty(m.wLeaveRemark)) || wThisWinLoss != 0) {
                    string _upDown = "";
                    if (wThisWinLoss > 0)
                        _upDown = "<wtxtWin>";
                    else if (wThisWinLoss == 0)
                        _upDown = "<wtxtDraw>";
                    else
                        _upDown = "<wtxtLoss>";

                    return "\r\n" + "上下數：" + _upDown + Func.FormatAmtWithBillionString(Func.GetValueByBase(wThisWinLoss), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + wOrgCurrCode;
                } else {
                    return "";
                }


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
                string _cap = "";
                string _leave = "";
                int _idx = 1;

                if (wDataList == null)
                    return _rtn;

                //List<ClientDetailModel> _currList = new List<ClientDetailModel>();
                //_currList = wDataList.GroupBy(g => g.wCurrCode).Select(s => new ClientDetailModel { wCurrCode = s.Key, wCapitalRemark = string.Empty, wLeaveRemark = string.Empty }).ToList();

                //foreach (var _curr in _currList) {
                //    _curr.wCapitalRemark = string.Join(" + ", wDataList.Where(m => m.wCurrCode == _curr.wCurrCode).Select(s => s.wCapitalRemark).Where(m => !string.IsNullOrEmpty(m)).ToList());
                //    _curr.wLeaveRemark = string.Join(" + ", wDataList.Where(m => m.wCurrCode == _curr.wCurrCode).Select(s => s.wLeaveRemark).Where(m => !string.IsNullOrEmpty(m)).ToList());
                //}

                //foreach (var _curr in _currList) {
                //    _cap = _cap + (string.IsNullOrEmpty(_curr.wCapitalRemark) ? "" : _curr.wCurrCode + " : " + _curr.wCapitalRemark + (_idx == _currList.Count ? "" : "\r\n"));
                //    _leave = _leave + (string.IsNullOrEmpty(_curr.wLeaveRemark) ? "" : _curr.wCurrCode + " : " + _curr.wLeaveRemark + (_idx == _currList.Count ? "" : "\r\n"));

                //    _idx++;
                //}

                //foreach (var _winLoss in wDataList) {

                //    _cap = _cap + _winLoss.wCapitalRemark + (string.IsNullOrEmpty(_winLoss.wCapitalRemark) ? "" : " " + _winLoss.wCurrCode + " + ");
                //    _leave = _leave + _winLoss.wLeaveRemark + (string.IsNullOrEmpty(_winLoss.wLeaveRemark) ? "" : " " + _winLoss.wCurrCode + " + ");

                //}

                _cap = string.Join(" + ", wDataList.Where(m => !string.IsNullOrEmpty(m.wCapitalRemark)).Select(s => s.wCapitalRemark));
                _cap += !string.IsNullOrEmpty(_cap) ? " " + wOrgCurrCode : "";

                if (wStatus == "C") {
                    _leave = string.Join(" + ", wDataList.Where(m => !string.IsNullOrEmpty(m.wLeaveRemark)).Select(s => s.wLeaveRemark));
                    _leave += !string.IsNullOrEmpty(_leave) ? " " + wOrgCurrCode : "";
                }
                _rtn = (_cap.Length == 0 ? "" : ("<wtxtCapital>" + "：" + _cap)) + (_leave.Length == 0 ? "" : ("\r\n" + "<wtxtExitTable>" + "：" + _leave));

                return _rtn;
            }
            set { wClientDetail = value; }
        }

        public List<SMSWinLossTripModel> wDataList { get; set; }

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
                _rtn += "<wtxtStayArea>" + "：" + wCountry;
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

        public string wTripTitle { get; set; }
        public DateTime wTripStartDateTime { get; set; }
        public DateTime wTripEndDateTime { get; set; }
        public string wTripPlayType { get; set; }
        public string wTripType { get; set; }
        public string wTripRemark { get; set; }
        public string wTripStatus { get; set; }
        public string wTripStartDateStr {
            get {
                return wTripStartDateTime.ToString(ConstantString.STR_DATE);
            }
            set { wTripStartDateStr = value; }
        }
        public string wTripEndDateStr {
            get {
                return wTripEndDateTime.ToString(ConstantString.STR_DATE);
            }
            set { wTripEndDateStr = value; }
        }
        public string wAdviceComplaintStr {
            get {
                var _link = wAdviceComplaintRowID != 0 ? string.Format("(crm://{0}?section=schedule&type={1}&id={2})", wAgentCodeIn, wAdviceComplaintType, wAdviceComplaintRowID) : "";
                var _format = wAdviceComplaintRowID != 0 ? "[{0} / {1} ({2})]" : "{0} / {1} ({2})";

                return string.Format(_format, wFinishAdviceComplaint, wTotalAdviceComplaint, ((wTotalAdviceComplaint != 0 ? (wFinishAdviceComplaint * 1.0 / wTotalAdviceComplaint * 1.0) : 0) * 100.0).ToString(ConstantString.STR_PERCENT_FORMAT_SHORT));

                //return "[" + wFinishAdviceComplaint + " / " + wTotalAdviceComplaint + " (" + ((wTotalAdviceComplaint != 0 ? (wFinishAdviceComplaint * 1.0 / wTotalAdviceComplaint * 1.0) : 0) * 100.0).ToString(ConstantString.STR_PERCENT_FORMAT_SHORT) + ")]" + _link;
            }
            set { wAdviceComplaintStr = value; }
        }
        public string wTripExpCategoryStr {
            get {
                string _rtn = "";

                foreach (var _item in wTripExpTransLst) {
                    _rtn = _rtn + "\r\n[" + _item.Key.Value.ToString(ConstantString.STR_DATE) + _item.Value + string.Format("](crm://{0}?section=schedule&type=BOOKING&date={1})", wAgentCodeIn, _item.Key.Value.ToString(ConstantString.STR_DATE));
                }

                return _rtn;
            }
            set { wTripExpCategoryStr = value; }
        }
        public string wLastTripCapitalStr {
            get {
                //if (wLastTripRid != 0)
                //    return "\r\n" + "上次行程本金：" + Func.FormatAmtWithBillionString(Func.GetValueByBase(wLastTripCapital), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + wCurrCode;
                //else
                //    return "";

                var _content = Func.FormatAmtWithBillionString(Func.GetValueByBase(wLastTripCapital), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + wCurrCode;

                if (wLastTripRid == 0) {
                    return "";
                } else {
                    if (wLastTripRid > 0) {
                        return "\r\n" + "上次行程本金：" + _content;
                    } else {
                        return "\r\n" + "上場本金：" + _content;
                    }
                }
            }
            set { wLastTripCapitalStr = value; }
        }

        public string wLastTripRollingStr {
            get {
                //if (wLastTripRid != 0)
                //    return "\r\n" + "上次行程轉碼：" + Func.FormatAmtWithBillionString(Func.GetValueByBase(wLastTripRolling), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + wCurrCode;
                //else
                //    return "";

                var _content = Func.FormatAmtWithBillionString(Func.GetValueByBase(wLastTripRolling), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + wCurrCode;

                if (wLastTripRid == 0) {
                    return "";
                } else {
                    if (wLastTripRid > 0) {
                        return "\r\n" + "上次行程轉碼：" + _content;
                    } else {
                        return "\r\n" + "上場轉碼：" + _content;
                    }
                }
            }
            set { wLastTripRollingStr = value; }
        }
        public string wLastTripWinLossStr {
            get {
                string _upDown = "";
                if (wLastTripWinLoss > 0)
                    _upDown = "<wtxtWin>";
                else if (wLastTripWinLoss == 0)
                    _upDown = "<wtxtDraw>";
                else
                    _upDown = "<wtxtLoss>";

                //if (wLastTripRid != 0)
                //    return "\r\n" + "上次行程上下數：" + _upDown + Func.FormatAmtWithBillionString(Func.GetValueByBase(wLastTripWinLoss), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + wCurrCode;
                //else
                //    return "";

                var _content = _upDown + Func.FormatAmtWithBillionString(Func.GetValueByBase(wLastTripWinLoss), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + wCurrCode;

                if (wLastTripRid == 0) {
                    return "";
                } else {
                    if (wLastTripRid > 0) {
                        return "\r\n" + "上次行程上下數：" + _content;
                    } else {
                        return "\r\n" + "上場上下數：" + _content;
                    }
                }
            }
            set { wLastTripWinLossStr = value; }
        }
        public string wMaxRollingKeyStr {
            get {
                var _link = string.Format("(crm://{0}?section=account_analysis)", wAgentCodeIn);
                return "[" + Func.FormatAmtWithBillionString(Func.GetValueByBase(wMaxRollingKey), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + wCurrCode + "]" + _link;
            }
            set { wMaxRollingKeyStr = value; }
        }
        public string wTotalWinLossStr {
            get {
                string _upDown = "";
                if (wTotalWinLoss > 0)
                    _upDown = "<wtxtWin>";
                else if (wTotalWinLoss == 0)
                    _upDown = "<wtxtDraw>";
                else
                    _upDown = "<wtxtLoss>";

                return _upDown + Func.FormatAmtWithBillionString(Func.GetValueByBase(wTotalWinLoss), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + wCurrCode;
            }
            set { wMaxRollingKeyStr = value; }
        }
        public string wTotalRollingStr {
            get {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wTotalRolling), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + wCurrCode;

            }
            set { wTotalRollingStr = value; }
        }
        public string wTotalWinLossRollingRatioStr {
            get {
                return ((wTotalRolling == 0 ? 0 : ((wTotalWinLoss * -1) / wTotalRolling)) * new decimal(100)).ToString(ConstantString.STR_PERCENT_FORMAT_SHORT);
            }
            set { wTotalWinLossRollingRatioStr = value; }
        }
        public string wMDContactNotesRemarkStr {
            get {
                string _rtn = "";

                foreach (var _item in wMDContactNotesRemarkLst) {
                    _rtn = _rtn + "\r\n" + _item;
                }

                return _rtn;
            }
            set { wMDContactNotesRemarkStr = value; }
        }
        public string wLastGiftAmountStr {
            get {
                var _link = wLastGiftRid != 0 ? string.Format("(crm://{0}?section=customer_contact&type=GIFT&id={1})", wAgentCodeIn, wLastGiftRid) : "";
                var _format = string.Empty;

                //if (wLastTripRid != 0)
                //    return string.Format(_format, (Func.FormatAmtWithBillionString(Func.GetValueByBase(wLastGiftAmount), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + wCurrCode), _link) + "\r\n";
                //else
                //    return "";

                if (wLastTripRid == 0) {
                    return "";
                } else {
                    if (wLastTripRid > 0) {
                        _format = wLastGiftRid != 0 ? "上次禮遇額：[{0}]{1}" : "上次禮遇額：{0}{1}";
                    } else {
                        _format = wLastGiftRid != 0 ? "上場禮遇額：[{0}]{1}" : "上場禮遇額：{0}{1}";
                    }

                    return string.Format(_format, (Func.FormatAmtWithBillionString(Func.GetValueByBase(wLastGiftAmount), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + wCurrCode), _link) + "\r\n";
                }
            }
            set { wLastGiftAmountStr = value; }
        }
        public string wGiftAmountStr {
            get {
                var _link = wGiftRid != 0 ? string.Format("(crm://{0}?section=customer_contact&type=GIFT&id={1})", wAgentCodeIn, wGiftRid) : "";
                if (wGiftRid != 0)
                    return "[" + Func.FormatAmtWithBillionString(Func.GetValueByBase(wGiftAmount), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + wCurrCode + "]" + _link;
                else
                    return Func.FormatAmtWithBillionString(Func.GetValueByBase(wGiftAmount), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + wCurrCode;
            }
            set { wGiftAmountStr = value; }
        }
        public string wCheckInCount {
            get {
                var _link = string.Format("(crm://{0}?section=schedule&date={1}&type=GAMING)", wAgentCodeIn, DateTime.Now.ToString(ConstantString.STR_DATE));
                return "[" + (wCheckInCount_O + wCheckInCount_C).ToString() + " (" + (wCheckInCount_O > 0 ? "<wtxtStay>" : "<wtxtCheckOut>") + ")]" + _link;
            }
            set { wCheckInCount = value; }
        }
        public int wCheckInCount_O { get; set; }
        public int wCheckInCount_C { get; set; }
        public int wFinishAdviceComplaint { get; set; }
        public int wTotalAdviceComplaint { get; set; }
        public decimal wTotalRolling { get; set; }
        public decimal wTotalWinLoss { get; set; }
        public decimal wMaxRollingKey { get; set; }
        public decimal wLastTripCapital { get; set; }
        public decimal wLastTripWinLoss { get; set; }
        public decimal wLastTripRolling { get; set; }
        public decimal wGiftAmount { get; set; }
        public decimal wLastGiftAmount { get; set; }
        public List<string> wMDContactNotesRemarkLst { get; set; }
        public Dictionary<DateTime?, string> wTripExpTransLst { get; set; }

        public string wTableName { get; set; }

        public long? wLastTripRid { get; set; }

        public string wAdviceComplaintType { get; set; }
        public long wAdviceComplaintRowID { get; set; }
        public long wGiftRid { get; set; }
        public long wLastGiftRid { get; set; }
        public string wContactRemark { get; set; }
        public string wOnSiteRemark { get; set; }

        public decimal wThisWinLoss { get; set; }
        public string wTripWinLossStr {
            get {
                string _upDown = "";
                if (wWinLoss > 0)
                    _upDown = "<wtxtWin>";
                else if (wWinLoss == 0)
                    _upDown = "<wtxtDraw>";
                else
                    _upDown = "<wtxtLoss>";

                if (wLatestStatus == "C")
                    return "\r\n" + "\r\n" + "行程總上下數：" + _upDown + Func.FormatAmtWithBillionString(Func.GetValueByBase(wWinLoss), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + wCurrCode;
                else
                    return "";
            }
            set { wTripWinLossStr = value; }
        }
        public string wTripRollingStr {
            get {
                if (wLatestStatus == "C")
                    return "\r\n" + "行程總轉碼：" + Func.FormatAmtWithBillionString(Func.GetValueByBase(wRolling), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + wCurrCode;
                else
                    return "";
            }
            set { wTripRollingStr = value; }
        }

        public long wRelateCustWLTranRID { get; set; }

        public string wOrgCurrCode { get; set; }

        public decimal wSuggestCompAmt { get; set; }

        public string wSuggestCompAmtStr {
            get {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wSuggestCompAmt), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + wCurrCode;
            }
            set { wSuggestCompAmtStr = value; }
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

        public decimal wThisRolling { get; set; }

        public DateTime? wDaysAfterLastCheckInDate { get; set; }

        public string wLastDayOfLastTripStr {
            get {
                return wDaysAfterLastCheckInDate.Value.ToString(ConstantString.STR_DATE);
            }
        }

        public string wTripPeriod {
            get {
                if (wLastDayOfTripExpTran.Key == null) {
                    return string.Format("{0} " + Lang.txtTo + " {1}", wTripStartDateStr, wTripEndDateStr);
                } else {
                    return string.Format("[{0} " + Lang.txtTo + " {1}](crm://{2}?section=schedule&type=BOOKING&date={3})",
                            wTripStartDateStr,
                            wTripEndDateStr,
                            wAgentCodeIn,
                            wLastDayOfTripExpTran.Key.Value.ToString(ConstantString.STR_DATE)
                        );
                }
            }
        }

        public KeyValuePair<DateTime?, string> wLastDayOfTripExpTran {
            get {
                return wTripExpTransLst.LastOrDefault();
            }
        }
    }

    public class ClientDetailModel {
        public string wCurrCode { get; set; }
        public string wCapitalRemark { get; set; }
        public string wLeaveRemark { get; set; }
    }
}
