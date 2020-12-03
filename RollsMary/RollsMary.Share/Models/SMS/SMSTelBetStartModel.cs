using System;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Share.Models.SMS {

    public class SMSTelBetStartModel {
        public long RowID { get; set; }

        public int wCompNo { get; set; }

        public string wCageCodeIn { get; set; }

        public string wAgentCode { get; set; }

        public string wAgentCodeIn { get; set; }


        private string __wAgentCName;

        public string wAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentCName);
            }
            set {
                __wAgentCName = value;
            }
        }


        private string __wAgentEName;
        public string wAgentEName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentEName);
            }
            set {
                __wAgentEName = value;
            }
        }



        private string __wCustCName;
        public string wCustCName {
            get {
                return Utils.GetSMSMaskClientName(__wCustCName, true);
            }
            set {
                __wCustCName = value;
            }
        }



        private string __wCustEName;
        public string wCustEName {
            get {
                return Utils.GetSMSMaskClientName(__wCustEName, true);
            }
            set {
                __wCustEName = value;
            }
        }

        public string wIDNo { get; set; }

        private string __wNickName;
        public string wNickName {
            get {
                return Utils.GetSMSMaskClientName(__wNickName);
            }
            set {
                __wNickName = value;
            }
        }

        public string wFeatureRemark { get; set; }

        public string wAddress { get; set; }

        public string wOccupation { get; set; }

        public string wPost { get; set; }

        public System.Nullable<char> wSex { get; set; }

        public System.Nullable<System.DateTime> wBirthDate { get; set; }

        public string wBirthNationality { get; set; }

        public string wIDType { get; set; }

        public string wIDNationality { get; set; }

        public string wHavephoto { get; set; }

        private string __wCName;
        public string wCName {
            get {
                return Utils.GetSMSMaskClientName(__wCName);
            }
            set {
                __wCName = value;
            }
        }

        public char wStatus { get; set; }

        public string wLikeRemark { get; set; }

        public System.Nullable<long> wUpdBy { get; set; }

        public System.Nullable<System.DateTime> wUpdDt { get; set; }

        public string wLineGrp { get; set; }

        public string wViewGrp { get; set; }

        public string wAgentCode_Display { get; set; }

        public string wAgentCode_Old { get; set; }

        public string wGroup { get; set; }

        public System.Nullable<long> wImportRid { get; set; }

        public string wTelbCurrCode { get; set; }

        public string wTelbWrittenLang { get; set; }

        public char wIsTelbet { get; set; }

        public string wTelbCustomerID { get; set; }

        public string wTelbPw { get; set; }

        public string wTelbSMS { get; set; }

        public string wTelbCreditType { get; set; }

        public System.Nullable<decimal> wTelbCredit { get; set; }

        public System.Nullable<System.DateTime> wTelbExpireDate { get; set; }

        public string wIsSetCustomerID { get; set; }

        public string wIsSetPassword { get; set; }

        public string wIsSetShadowPw { get; set; }

        public System.Nullable<decimal> wTelBChip { get; set; }

        public decimal wTelbBPlayRatio { get; set; }

        public string wTelbCustomerNumID { get; set; }

        public string wTelbShadowLoginID { get; set; }

        public string wTelbShadowLoginPw { get; set; }

        public string wTelbCashType { get; set; }

        public string wType { get; set; }

        public string wEliteCodeIn { get; set; }

        public string wGameOpUserId { get; set; }

        public string wCageCName { get; set; }

        public string wCageEName { get; set; }

        public decimal wTelbCreditAvaliable { get; set; }

        public decimal wTelbRolling { get; set; }

        public string wTelbPassword { get; set; }

        public string wTelbShadowPassword { get; set; }

        public string wExtNo { get; set; }



        private string __wCustName;
        public string wCustName {
            get {
                return Utils.GetSMSMaskClientName(__wCustName, true);
            }
            set {
                __wCustName = value;
            }
        }

        public decimal wCapitalAmt { get; set; }

        public string wCapitalAmtStr {
            get {
                return Func.FormatAmtWithBillionString(Math.Abs(Func.GetValueByBase(wCapitalAmt)), wTelbWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
            }
            set { wCapitalAmtStr = value; }
        }

        public decimal wTableCheckOutAmt { get; set; }

        public string wTableCheckOutAmtStr {
            get {
                return Func.FormatAmtWithBillionString(Math.Abs(Func.GetValueByBase(wTableCheckOutAmt)), wTelbWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
            }
            set { wTableCheckOutAmtStr = value; }
        }

        public decimal wWinLossAmt { get; set; }

        public string wWinLossAmtStr {
            get {
                string _rtn = "";
                if (wWinLossAmt > 0)
                    _rtn = "<wtxtUp>";
                else if (wWinLossAmt == 0)
                    _rtn = "<wtxtLevel>";
                else
                    _rtn = "<wtxtDown>";

                return _rtn + Func.FormatAmtWithBillionString(Math.Abs(Func.GetValueByBase(wWinLossAmt)), wTelbWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
            }
            set { wWinLossAmtStr = value; }
        }

        public string wGunner { get; set; }

        public DateTime wBettingTime { get; set; }

        public string wSMSTitle_CName { get; set; }

        public string wSMSTitle_EName { get; set; }

        public string wWebSite { get; set; }

        public bool wShowRollingAmt { get; set; }
    }
}