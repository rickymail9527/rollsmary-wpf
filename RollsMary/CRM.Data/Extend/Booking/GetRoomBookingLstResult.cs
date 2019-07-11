using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class GetBookingRoomLstResult {
        [DataMember]
        public string wHints { get; set; }

        [DataMember]
        public string wHotelRoomCodeAndName { get; set; }
    }
}
