using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class SetBookingResult {
        //擴展這個 用於將日期裝換成string類型 解決時區問題
        [DataMember]
        public string wDepositDebitDate { get; set; }

        [DataMember]
        public string wCancelDebitDate { get; set; }

        [DataMember]
        public string wCancelDate { get; set; }

        [DataMember]
        public string wDebitDate { get; set; }

        [DataMember]
        public string wExpDateTime { get; set; }
    }
}
