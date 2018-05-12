using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetBookingHotelRt : BaseListRt {
        [DataMember]
        public long? pBookingHotelRid { get; set; }
    }
}