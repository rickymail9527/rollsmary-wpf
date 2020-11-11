using System;

namespace RollsMary.Share.Models.SMS {
    public class SMSIOURejectModel {
        public string wCageName { get; set; }

        public string wReason { get; set; }

        public string wApprovedBy { get; set; }

        public DateTime wUpdDt { get; set; }

        public string wShift { get; set; }

        public string wAgentCodeIn { get; set; }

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

        public string wAgentCodeIn_Auth { get; set; }

        public string wTelbCustomerID { get; set; }

        public long wCustomer { get; set; }


        private string __wCustCName;
        public string wCustCName {
            get {
                return Utils.GetSMSMaskClientName(__wCustCName, true);
            }
            set {
                __wCustCName = value;
            }
        }

        public string wAgentCodeIn_Auth_Display { get; set; }

        public string wRole { get; set; }

        public string wCurrCodeDisplay { get; private set; }

        public string _wCurrCode { get; set; }
        public string wCurrCode { get { return _wCurrCode; } set { _wCurrCode = value; wCurrCodeDisplay = _wCurrCode?.ToSMSLvl3Tag(); } }


        public Nullable<decimal> wAmount { get; set; }

        public string wShowCreditInfo { get; set; }

        public string wShowUpLvlCreditInfo { get; set; }

        public string wShowUpLvlCreditInfoStr { get; set; }

        public string wShowCreditInfoStr { get; set; }

        public string wRemark { get; set; }

        public string wWrittenLang { get; set; }

        public DateTime wShiftDate { get; set; }

        public string wRoleStr {
            get {
                string _rtn = string.Empty;
                switch (wRole) {
                    case "OWNER":
                        _rtn = "<wtxtAuthIdentity_OWNER> " + wAgentCName;
                        break;
                    case "CUSTOMER":
                        _rtn = "<wtxtAuthIdentity_CLIENT> " + wCustCName;
                        break;
                    case "AUTH":
                        _rtn = "<wtxtAuthIdentity_AUTH> " + wAgentCodeIn_Auth_Display;
                        break;
                    case "TELEBET":
                        _rtn = "<wtxtAuthIdentity_TELB> " + wTelbCustomerID;
                        break;
                }
                return _rtn;
            }
            set { }
        }

        public string wAmountStr {
            get {
                return Global.Func.SMSFormatAmtWithBillionString(Global.Func.GetValueByBase(wAmount), "CHN", Global.Constants.ConstantString.STR_AMT_FORMAT, 'Y');
            }
            set { }
        }

        public string wUpdBy { get; set; }

        public string wIsPreview { get; set; }

        public string wContent { get; set; }
    }
}
