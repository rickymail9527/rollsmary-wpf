using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {

    [DataContract]
    public class GetFerryDetailsByPackageIdRt : BaseListRt {

        [DataMember]
        public long pwTravelPackageId { get; set; }

        [DataMember]
        public string pwFerryStatus { get; set; }

        [DataMember]
        public string pwTravelPackageStatus { get; set; }
    }
}
