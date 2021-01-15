using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class GetBookingHotelResult {
        [DataMember]
        public string wStartDt { get; set; }

        [DataMember]
        public string wEndDt { get; set; }

        // 輔助 Update 部門酒店訂房 eDeptRespRoom.wBookingRid = eBookingHotel.wBookingRid
        [DataMember]
        public long wDeptRespRoomRid { get; set; }
    }
}
