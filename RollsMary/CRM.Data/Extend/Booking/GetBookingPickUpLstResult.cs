using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class GetBookingPickUpLstResult {
        [DataMember]
        public string wDepartAirportByCodeAndNameAndCity { get; set; }

        [DataMember]
        public string wDestinationByCodeAndNameAndCity { get; set; }
    }
}
