using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetBookingTourGuideRt : BaseListRt {

        [DataMember]
        public long? pBookingRid { get; set; }

        [DataMember]
        public long? pTravelPackageRid { get; set; }

    }
}
