using System;
using ToolsBox.Util;

namespace ToolsBox.Model {

    public class SMSWinLossModel {

        public Nullable<long> RowID { get; set; }
        public string wAccountType { get; set; }
        public string wAccountTypeStr {
            get {
                return "<wtxtAccountType" + wAccountType + ">";
            }
        }
        public string wAgentCode { get; set; }
        public string wAgentCode_Display { get; set; }
        public string wAgentName { get; set; }
        public string wAgentWrittenLang { get; set; }
        public string wAgentStaffName { get; set; }
        public string wAgentType { get; set; }
        public string wAppliedBy { get; set; }
        public string wBPlayAgentPortionStr { get; set; }
        public string wBPlayRefNo { get; set; }
        public Nullable<decimal> wCapital { get; set; }
        public string wCapitalStr {
            get {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wCapital), wAgentWrittenLang, "#,##0.####", 'Y');
            }
        }
        public string wCapitalRemark { get; set; }
        public string wCompStaffTel { get; set; }
        public Nullable<decimal> wCredit { get; set; }
        public string wCreditStr {
            get {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wCredit), wAgentWrittenLang, "#,##0.####", 'Y');
            }
        }
        public string wCurrCode { get; set; }
        public string wCustName { get; set; }
        public Nullable<decimal> wCustWinLoss { get; set; }
        public Nullable<int> wDailyClientCount { get; set; }
        public Nullable<int> wDailyTtlClientCount { get; set; }
        public Nullable<int> wDaysAfterLastCheckIn { get; set; }
        public string wDaysAfterLastCheckInStr {
            get { return wDaysAfterLastCheckIn == null ? "" : ((int)wDaysAfterLastCheckIn).ToString(); }
        }
        public Nullable<DateTime> wEndTime { get; set; }
        public string wEndTimeStr {
            get {
                if (wEndTime == null)
                    return "";
                return Func.ConvertDateFormat(((DateTime)wEndTime), "yyyy-MM-dd HH:mm", "Y");
            }
        }
        public string wStayTimeStr {
            get {
                if (wEndTime == null || wStartTime == null)
                    return "";

                return (((DateTime)wEndTime) - ((DateTime)wStartTime)).TotalHours.ToString("#,##0.#");
            }
        }
        public string wIsCageFirst { get; set; }
        public string wIsGrpFirst { get; set; }
        public string wIsHighDeposit { get; set; }
        public string wIsShare { get; set; }
        public string wIsShareMth { get; set; }

        public string wAgentIdentity {
            get {
                string _rtn = "";
                string _agentType = "";

                if (wIsShare == "Y") {
                    _agentType = _agentType + "," + "<wtxtShare>";
                }
                if (wIsHighDeposit == "Y") {
                    _agentType = _agentType + "," + "<wtxtHighDeposit>";
                }
                if (wIsShareMth == "Y") {
                    _agentType = _agentType + "," + "<wtxtMthInt>";
                }

                if (_agentType != "") {
                    _agentType = _agentType.Substring(1);
                    _rtn = "\r\n" + "<wtxtAgentIdentity" + "：" + _agentType;
                }
                else {
                    _rtn = "";
                }

                return _rtn;
            }
        }
        public string wLeaveRemark { get; set; }
        public string wLevelType { get; set; }
        public string wOperateType { get; set; }
        public string wOperateTypeStr {
            get {
                return "[" + "<wtxt" + wOperateType + ">" + "]";
            }
        }
        public Nullable<int> wOtherCount { get; set; }
        public Nullable<decimal> wOutStanding { get; set; }
        public string wOutStandingStr {
            get {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wOutStanding), wAgentWrittenLang, "#,##0.####", 'Y');
            }
        }
        public Nullable<int> wRollCount { get; set; }
        public Nullable<decimal> wRolling { get; set; }
        public string wRollingStr {
            get {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wRolling), wAgentWrittenLang, "#,##0.####", 'Y') + wCurrCode;
            }
        }
        public Nullable<int> wShareCount { get; set; }
        public Nullable<DateTime> wStartTime { get; set; }
        public string wStartTimeStr {
            get {
                if (wStartTime == null)
                    return "";
                return Func.ConvertDateFormat(((DateTime)wStartTime), "yyyy-MM-dd HH:mm", "Y");
            }
        }
        public string wStatus { get; set; }
        public Nullable<int> wThisMonthCageCount { get; set; }
        public Nullable<int> wThisMonthGrpCount { get; set; }
        public Nullable<decimal> wThisMthRolling { get; set; }
        public Nullable<int> wTtlAgentCount { get; set; }
        public string wUpAgentCode_Display { get; set; }
        public string wUpAgentName { get; set; }
        public string wUpdBy { get; set; }
        public Nullable<DateTime> wUpdDt { get; set; }
        public string wUsrID { get; set; }
        public Nullable<int> wVIPCount { get; set; }
        public Nullable<int> wVVIPCount { get; set; }
        public Nullable<decimal> wWinLoss { get; set; }
        public string wWinLossStr {
            get {
                string _upDown = "";
                if (wWinLoss > 0)
                    _upDown = "<wtxtWin>";
                else if (wWinLoss == 0)
                    _upDown = "<wtxtDraw>";
                else
                    _upDown = "<wtxtLoss>";

                return _upDown + Func.FormatAmtWithBillionString(Func.GetValueByBase(wWinLoss), wAgentWrittenLang, "#,##0.####", 'Y').Replace("-", "");
            }
        }

        public string wAgentCountStr {
            get {
                string _agentCount = "";
                string _rtn = "";
                if (wShareCount != 0 || wVVIPCount != 0 || wVIPCount != 0 || wOtherCount != 0) {
                    _agentCount = "(";

                    if (wVIPCount != 0) {
                        _agentCount = _agentCount + "<wtxtVIP>" + "[" + wVIPCount + "],";
                    }

                    if (wVVIPCount != 0) {
                        _agentCount = _agentCount + "<wtxtVVIP>" + "[" + wVVIPCount + "],";
                    }

                    if (wShareCount != 0) {
                        _agentCount = _agentCount + "<wtxtShare>" + "[" + wShareCount + "],";
                    }

                    if (wOtherCount != 0) {
                        _agentCount = _agentCount + "<wtxtOtherClient>" + "[" + wOtherCount + "],";
                    }

                    //Remove Last Environment.NewLine;
                    _agentCount = _agentCount.Remove(_agentCount.Length - 1);
                    _agentCount = _agentCount + ")";
                }

                return _rtn;
            }
        }

        public string wClientDetail { get; set; }
        public int wCount { get; set; }
        public string wLang { get; set; }
        public string wCompName { get; set; }
    }
}