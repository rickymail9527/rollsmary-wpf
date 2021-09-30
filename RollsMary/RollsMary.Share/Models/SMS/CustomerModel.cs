using System;

namespace RollsMary.Share.Models.SMS {

    public class CustomerModel {
        public long RowID { get; set; }

        public string wAddress { get; set; }

        private string __wAgentCName;
        public string wAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentCName);
            }
            set {
                __wAgentCName = value;
            }
        }

        public string wAgentCode { get; set; }

        public string wAgentCode_Display { get; set; }

        public string wAgentCode_Old { get; set; }

        public string wAgentCodeIn { get; set; }


        private string __wAgentEName;
        public string wAgentEName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentEName);
            }
            set {
                __wAgentEName = value;
            }
        }

        public Nullable<DateTime> wBirthDate { get; set; }

        public string wBirthNationality { get; set; }

        public string wCageCodeIn { get; set; }


        private string __wCName;

        public string wCName {
            get {
                return Utils.GetSMSMaskClientName(__wCName);
            }
            set {
                __wCName = value;
            }
        }

        public int wCompNo { get; set; }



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


        public string wFeatureRemark { get; set; }

        public string wGroup { get; set; }

        public string wHavephoto { get; set; }

        public byte[] wIDCopy { get; set; }

        public string wIDNationality { get; set; }

        public string wIDNo { get; set; }

        public string wIDType { get; set; }

        public Nullable<long> wImportRid { get; set; }

        public string wIsSetCustomerID { get; set; }

        public string wIsSetPassword { get; set; }

        public string wIsTelbet { get; set; }

        public string wLikeRemark { get; set; }

        public string wLineGrp { get; set; }


        private string __wNickName;
        public string wNickName {
            get {
                return Utils.GetSMSMaskClientName(__wNickName);
            }
            set {
                __wNickName = value;
            }
        }

        public string wOccupation { get; set; }

        public string wPost { get; set; }

        public string wSex { get; set; }

        public string wStatus { get; set; }

        public Nullable<decimal> wTelBChip { get; set; }

        public Nullable<decimal> wTelbCredit { get; set; }

        public string wTelbCreditType { get; set; }

        public string wTelbCurrCode { get; set; }

        public string wTelbCustomerID { get; set; }

        public Nullable<DateTime> wTelbExpireDate { get; set; }

        public string wTelbPw { get; set; }

        public string wTelbSMS { get; set; }

        public string wTelbWrittenLang { get; set; }

        public Nullable<long> wUpdBy { get; set; }

        public Nullable<DateTime> wUpdDt { get; set; }

        public string wViewGrp { get; set; }

        public string wMaster { get; set; }

        public string wSelected { get; set; }

        public string wCageCName { get; set; }

        public string wCageEName { get; set; }

        public decimal wTelbCreditAvaliable { get; set; }

        public decimal wTelbRolling { get; set; }

        public string wTelbPassword { get; set; }
    }
}