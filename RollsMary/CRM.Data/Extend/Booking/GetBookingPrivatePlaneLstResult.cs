using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class GetBookingPrivatePlaneLstResult {
        [DataMember]
        public string wDepartureAirportAndCity { get; set; }

        [DataMember]
        public string wArrivalAirportAndCity { get; set; }
    }
}
