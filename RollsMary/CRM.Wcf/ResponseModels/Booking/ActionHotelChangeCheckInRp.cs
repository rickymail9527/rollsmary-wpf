using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class ActionHotelChangeCheckInRp : BaseRp {
        [DataMember]
        public long wBookingRoomRid { get; set; }

        [DataMember]
        public long wHotelChangeRid { get; set; }
    }
}