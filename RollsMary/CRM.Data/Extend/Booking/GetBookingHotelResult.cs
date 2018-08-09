using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class GetBookingHotelResult {
        [DataMember]
        public string wStartDt { get; set; }

        [DataMember]
        public string wEndDt { get; set; }
    }
}
