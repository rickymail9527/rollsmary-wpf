using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class ActionBookingGolfCourseRp : BaseRp {
        [DataMember]
        public long wBookingRid { get; set; }

        [DataMember]
        public long wGolfBookingRid { get; set; }
    }
}
