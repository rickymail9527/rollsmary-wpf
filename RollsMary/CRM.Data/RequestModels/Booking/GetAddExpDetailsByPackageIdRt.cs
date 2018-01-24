using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {

    [DataContract]
    public class GetAddExpDetailsByPackageIdRt : BaseListRt {

        [DataMember]
        public long pwTravelPackageId { get; set; }

        [DataMember]
        public string pwAddExpStatus { get; set; }

        [DataMember]
        public string pwTravelPackageStatus { get; set; }
    }
}
