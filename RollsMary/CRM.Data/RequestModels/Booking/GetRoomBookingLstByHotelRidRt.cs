using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetRoomBookingLstByHotelRidRt : BaseListRt {
        [DataMember]
        public long? pBookingHotelRid { get; set; }
        [DataMember]
        public long? pBookingRid { get; set; }
    }
}