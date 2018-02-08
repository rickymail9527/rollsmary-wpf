using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetBookingHotelRt : BaseListRt {
        [DataMember]
        public long? pHotelRequestRid { get; set; }
        [DataMember]
        public long? pHotelBookingRid { get; set; }
    }
}