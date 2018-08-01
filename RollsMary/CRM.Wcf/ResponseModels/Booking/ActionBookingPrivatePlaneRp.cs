using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class ActionBookingPrivatePlaneRp : BaseRp {

        [DataMember]
        public long pBookingRid { get; set; }
    }
}