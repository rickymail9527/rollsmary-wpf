using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class SetHotelBookingRequestResult {
        [DataMember]
        public string wEndDt { get; set; }

        [DataMember]
        public string wStartDt { get; set; }
    }
}
