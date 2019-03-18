using System.Collections.ObjectModel;

namespace CRM.Booking.Model {
    public class AssignedRoomBookingDetailsModel {
        public ObservableCollection<AssignedRoomBookingDetailsModel> AssignedRoomResult { get; set; }
        public long? RowId { get; set; }
        public long? HotelRid { get; set; }
        public long? RoomRid { get; set; }
        public string ServiceCounterName { get; set; }
        public string HotelName { get; set; }
        public int? QtyApproved { get; set; }
        public int? QtyConfirmed { get; set; }
        public string RefNo { get; set; }
        public string Status { get; set; }
        public char? IsRejected { get; set; }
        public string Remark { get; set; }
    }
}
