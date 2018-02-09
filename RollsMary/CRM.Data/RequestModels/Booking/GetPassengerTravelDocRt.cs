using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetPassengerTravelDocRt : BaseListRt {
        [DataMember]
        public long? pPassengerRid { get; set; }
        [DataMember]
        public long? pBookingRid { get; set; }
        [DataMember]
        public long? pRoomBookingRid { get; set; }

    }
}