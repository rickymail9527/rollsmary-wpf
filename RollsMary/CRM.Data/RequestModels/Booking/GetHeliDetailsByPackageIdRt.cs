using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {

    [DataContract]
    public class GetHeliDetailsByPackageIdRt : BaseListRt {

        [DataMember]
        public long pwTravelPackageId { get; set; }

        [DataMember]
        public string pwHeliStatus { get; set; }

        [DataMember]
        public string pwTravelPackageStatus { get; set; }
    }
}
