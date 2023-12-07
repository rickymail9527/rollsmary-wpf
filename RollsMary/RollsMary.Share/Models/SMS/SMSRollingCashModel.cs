using System;
using System.Collections.Generic;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Share.Models.SMS {

    public class SMSRollingCashModel {
        public System.Nullable<long> RowID { get; set; }

        public System.Nullable<int> wCompNo { get; set; }

        public string wCageCodeIn { get; set; }

        public string wCageCName { get; set; }

        public string wCageEName { get; set; }

        public DateTime wRollDateTime { get; set; }

        public System.Nullable<decimal> wRolling { get; set; }

        public string wRemark { get; set; }

        public System.Nullable<long> wUpdBy { get; set; }

        public System.Nullable<System.DateTime> wUpdDt { get; set; }

        public string wAgentcodeIn { get; set; }

        public string wUsrId { get; set; }

        public string wUsrCName { get; set; }

        public string wAgentLine { get; set; }


        private string __wCName;
        public string wCName {
            get {
                return Utils.GetSMSMaskClientName(__wCName);
            }
            set {
                __wCName = value;
            }
        }


        private string __wEName;
        public string wEName {
            get {
                return Utils.GetSMSMaskClientName(__wEName);
            }
            set {
                __wEName = value;
            }
        }

        public string wAgentCode_Display { get; set; }

        public System.Nullable<decimal> wRollingCashAmt { get; set; }

        public System.Nullable<decimal> wRollingCashRtnAmt { get; set; }

        public string wCurrCodeDisplay { get; private set; }

        public string _wCurrCode { get; set; }
        public string wCurrCode { get { return _wCurrCode; } set { _wCurrCode = value; wCurrCodeDisplay = _wCurrCode?.ToSMSLvl3Tag(); } }

        public string wBPlayRefNo { get; set; }

        public string wBPlayAgentPortionStr { get; set; }

        public string wBPlayCompAgentPortionStr { get; set; }

        private string _wRollingCashAmtRtnStr { get; set; }

        public string wRollingCashAmtRtnStr {
            get {
                string _rtn = "";
                //_rtn = Func.FormatAmtWithBillionString(Func.GetValueByBase(wRollingCashRtnAmt), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
                _rtn = "-" + Func.FormatAmtWithBillionString(Func.GetValueByBase(wRollingCashRtnAmt), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
                return _rtn;
            }
            set {
                _wRollingCashAmtRtnStr = value;
            }
        }

        private string _wRollingCashAmtStr;

        public string wRollingCashAmtStr {
            get {
                string _rtn = "";
                _rtn = Func.FormatAmtWithBillionString(Func.GetValueByBase(wRollingCashAmt), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
                return _rtn;
            }
            set {
                _wRollingCashAmtStr = value;
            }
        }

        public string wWrittenLang { get; set; }


        private string __wTelbCustCName;
        public string wTelbCustCName {
            get {
                return Utils.GetSMSMaskClientName(__wTelbCustCName, true);
            }
            set {
                __wTelbCustCName = value;
            }
        }

        public string wHasIOU { get; set; }

        public decimal wOutStandingAmt { get; set; }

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

        public List<string> wAgentIdentityList { get; set; }

        public string wAgentIdentityStr {
            get {
                string _rtnStr = "";

                if (wAgentIdentityList.Count > 0) {
                    _rtnStr = string.Join("\r\n         ", wAgentIdentityList);

                    _rtnStr += " \r\n";
                }

                return _rtnStr;
            }

            set { wAgentIdentityStr = value; }
        }

        // OP#530 B數(現金/卡錢) 新增出碼人
        public string wBPlayCustName { get; set; } 
    }
}
