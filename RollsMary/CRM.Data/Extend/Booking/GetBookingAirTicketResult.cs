using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class GetBookingAirTicketResult {
        [DataMember]
        public string wExpiryDate { get; set; }
    }
}
