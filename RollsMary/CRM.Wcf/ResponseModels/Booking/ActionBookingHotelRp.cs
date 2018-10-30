using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class ActionBookingHotelRp : BaseRp {
        [DataMember]
        public long? pHotelBookingRid { get; set; }
    }
}