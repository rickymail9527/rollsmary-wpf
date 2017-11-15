using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class GetHotelBookingRequestResult {
        private long _wBookingRowID;

        [DataMember]
        public long wBookingRowID {
            get { return _wBookingRowID; }
            set { _wBookingRowID = value; }
        }
    }
}
