using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class GetBookingAirTicketLstResult {
        [DataMember]
        public string wFirstDepartureAirportAndCity { get; set; }

        [DataMember]
        public string wSecondArrivalAirportAndCity { get; set; }
    }
}
