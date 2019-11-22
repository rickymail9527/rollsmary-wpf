using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class GetBookingCheckInServiceByTravelPkgRidResult {
        //擴展這個 用於將日期裝換成string類型 解決時區問題
        [DataMember]
        public string wArrivalDateTime { get; set; }

        [DataMember]
        public string wDepartDateTime { get; set; }

        [DataMember]
        public string wArrivalDateTimeToG15nG16 { get; set; }

    }
}
