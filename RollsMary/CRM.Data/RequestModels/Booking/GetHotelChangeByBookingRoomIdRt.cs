using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetHotelChangeByBookingRoomIdRt : BaseListRt {
        [DataMember]
        public long pBookingRoomRid { get; set; }

        [DataMember]
        public bool pIsForChangeCheckIn { get; set; }

        [DataMember]
        public long pHotelChangeRid { get;set; }
    }
}