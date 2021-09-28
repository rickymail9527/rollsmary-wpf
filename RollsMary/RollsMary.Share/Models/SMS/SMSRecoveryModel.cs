namespace RollsMary.Share.Models.SMS {
    public class SMSRecoveryModel {
        public System.Nullable<long> RowID { get; set; }

        public System.Nullable<long> wReferRid { get; set; }

        public string wType { get; set; }

        public System.Nullable<System.DateTime> wCurDateTime { get; set; }

        public System.Nullable<char> wIsRecovered { get; set; }

        public System.Nullable<System.DateTime> wRecoverDateTime { get; set; }

        public string wJsonRequest { get; set; }

        public string wJsonContent { get; set; }
    }
}
