using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class GetHotelBookingRequestResult {
        [DataMember]
        public long wBookingRowID { get; set; }
    }
}
