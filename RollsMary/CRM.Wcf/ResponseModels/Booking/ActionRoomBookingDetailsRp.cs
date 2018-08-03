using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class ActionRoomBookingDetailsRp : BaseRp {
        [DataMember]
        public long wBookingRid { get; set; }

        [DataMember]
        public long wBookingRoomRid { get; set; }

        [DataMember]
        public int wSeqNo { get; set; }
    }
}