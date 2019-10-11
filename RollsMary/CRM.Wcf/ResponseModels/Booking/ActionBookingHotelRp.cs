using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class ActionBookingHotelRp : BaseRp {
        [DataMember]
        public long? pBookingRid { get; set; }

        [DataMember]
        public long? pHotelBookingRid { get; set; }
    }
}