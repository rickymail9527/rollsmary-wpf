using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {

    [DataContract]
    public class GetBookingHeliByTravelPkgRidRt : BaseListRt {

        [DataMember]
        public long pTravelPkgRid { get; set; }

        [DataMember]
        public string pHeliStatus { get; set; }

        [DataMember]
        public string pTravelPackageStatus { get; set; }
    }
}
