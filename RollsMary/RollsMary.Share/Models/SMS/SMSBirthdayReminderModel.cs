using System;
using System.Collections.Generic;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Models.SMS {
    public class SMSBirthdayReminderModel {
        public string wAgentCodeIn { get; set; }

        public string wAgentCode_Old { get; set; }

        public string wAgentCode_Display { get; set; }


        private string __wAgentCName;
        public string wAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentCName);
            }
            set {
                __wAgentCName = value;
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

        public string wAgentCNameStr {
            get {
                return wAgentCName + (string.IsNullOrEmpty(wAgentNickName) ? "" : string.Format("({0})", wAgentNickName));
            }
        }

        public string wMDBOSSCodeIn { get; set; }



        private string __wMDBOSSCName;
        public string wMDBOSSCName {
            get {
                return Utils.GetSMSMaskClientName(__wMDBOSSCName);
            }
            set {
                __wMDBOSSCName = value;
            }
        }


        private string __wMDBOSSNickName;
        public string wMDBOSSNickName {
            get {
                return Utils.GetSMSMaskClientName(__wMDBOSSNickName);
            }
            set {
                __wMDBOSSNickName = value;
            }
        }

        public string wMDBOSSCNameStr {
            get {
                return Lang.txtMDBossTips + "：" + wMDBOSSCName + (string.IsNullOrEmpty(wMDBOSSNickName) ? "" : string.Format("({0})", wMDBOSSNickName));
            }
        }

        public string wAgentType { get; set; }

        public string wAccountType { get; set; }

        public string wIsStar { get; set; }

        public System.Nullable<System.DateTime> wBirthDate { get; set; }

        public string wBirthdayStr {
            get {
                return wBirthDate.Value.ToString(ConstantString.STR_DATE);
            }
        }

        public System.Nullable<int> wAge { get; set; }

        public string wCountry { get; set; }

        public string wProvince { get; set; }

        public string wCity { get; set; }

        public string wCounty { get; set; }

        public string wStayArea {
            get {
                return wCountry + wProvince + wCity + wCounty;
            }
        }

        public string wTel { get; set; }

        public decimal? wCapitalAmt { get; set; }

        public string wCapitalStr {
            get {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wCapitalAmt), "HKG", ConstantString.STR_AMT_FORMAT, 'Y') + "HKD";
            }
        }

        public decimal? wMthInterestAmt { get; set; }

        public decimal? wCreditAmt { get; set; }

        public decimal? wCreditCapitalAmt { get; set; }

        public decimal? wMasterCasinoCreditAmt { get; set; }

        public decimal? wCashLoanAmt { get; set; }

        public string wCreditStr {
            get {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wCreditAmt + wCreditCapitalAmt + wMasterCasinoCreditAmt + wCashLoanAmt), "HKG", ConstantString.STR_AMT_FORMAT, 'Y') + "HKD";
            }
        }

        public int? wDaysAfterLastInDate { get; set; }

        public string wDaysAfterLastInDateStr {
            get {
                return wDaysAfterLastInDate.Value >= 0 ? wDaysAfterLastInDate + "天" : "";
            }
        }

        public System.Nullable<System.DateTime> wLastInDate { get; set; }

        public string wLastInDateStr {
            get {
                return wLastInDate != null ? wLastInDate.Value.ToString(ConstantString.STR_DATE) : "";
            }
        }

        public decimal? wTotalRollingHKD { get; set; }

        public string wTotalRollingHKDStr {
            get {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wTotalRollingHKD), "HKG", ConstantString.STR_AMT_FORMAT, 'Y') + "HKD";
            }
        }

        public decimal? wTotalWinLossHKD { get; set; }

        public string wTotalWinLossHKDStr {
            get {
                string _upDown = "";
                if (wTotalWinLossHKD > 0)
                    _upDown = "<wtxtWin>";
                else if (wTotalWinLossHKD == 0)
                    _upDown = "<wtxtDraw>";
                else
                    _upDown = "<wtxtLoss>";

                return _upDown + Func.FormatAmtWithBillionString(Func.GetValueByBase(wTotalWinLossHKD), "HKG", ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + "HKD";
            }
        }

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
    }
}
