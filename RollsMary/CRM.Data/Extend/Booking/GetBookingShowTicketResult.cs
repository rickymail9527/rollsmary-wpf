using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class GetBookingShowTicketResult {
        //擴展這個 用於將日期裝換成string類型 解決時區問題
        [DataMember]
        public string wShowDateTime { get; set; }
        [DataMember]
        public string wGetTicketDateTime { get; set; }

    }
}
