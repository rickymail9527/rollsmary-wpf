using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetBookingLeadingRt : BaseListRt {

        [DataMember]
        public long? pBookingRid { get; set; }

        [DataMember]
        public long? pTravelPackageRid { get; set; }

    }
}
