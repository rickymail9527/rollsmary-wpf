using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetHotelListRt : BaseListRt {
        [DataMember]
        public char? pIsLoadBaseHotel { get; set; }

        [DataMember]
        public long? pHotelRequestRid { get; set; }

        [DataMember]
        public long? pBookingRid { get; set; }
    }
}