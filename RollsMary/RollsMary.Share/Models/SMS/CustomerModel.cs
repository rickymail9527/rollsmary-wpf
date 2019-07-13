using System;

namespace RollsMary.Share.Models.SMS {

    public class CustomerModel {
        public long RowID { get; set; }

        public string wAddress { get; set; }

        public string wAgentCName { get; set; }

        public string wAgentCode { get; set; }

        public string wAgentCode_Display { get; set; }

        public string wAgentCode_Old { get; set; }

        public string wAgentCodeIn { get; set; }

        public string wAgentEName { get; set; }

        public Nullable<DateTime> wBirthDate { get; set; }

        public string wBirthNationality { get; set; }

        public string wCageCodeIn { get; set; }

        public string wCName { get; set; }

        public int wCompNo { get; set; }

        public string wCustCName { get; set; }

        public string wCustEName { get; set; }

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

        public string wNickName { get; set; }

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