using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetHotelDailyCheckInRecordByRoombookingIdRt : BaseListRt {
        [DataMember]
        public long pBookingRoomRId { get; set; }
    }
}