using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class GetRoomBookingDetailsResult {
        private string _wHints;
        private string _wHotelRoomCodeAndName;

        [DataMember]
        public string wHints {
            get { return _wHints; }
            set { _wHints = value; }
        }

        [DataMember]
        public string wHotelRoomCodeAndName {
            get { return _wHotelRoomCodeAndName; }
            set { _wHotelRoomCodeAndName = value; }
        }
    }
}
