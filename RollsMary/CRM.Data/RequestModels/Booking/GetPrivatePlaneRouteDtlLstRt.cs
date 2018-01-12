using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetPrivatePlaneRouteDtlLstRt : BaseListRt {

        [DataMember]
        public long pBookingPrivatePlaneRid { get; set; }
        [DataMember]
        public char? pStatus { get; set; }
    }
}
