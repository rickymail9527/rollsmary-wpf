using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class GetBookingRoomByBookingRidResult {
        [DataMember]
        public string wHints { get; set; }

        [DataMember]
        public string wHotelRoomCodeAndName { get; set; }
    }
}
