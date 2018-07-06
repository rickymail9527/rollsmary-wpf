using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {

    [DataContract]
    public class GetBookingTourDetailsByPackageIdRt : BaseListRt {

        [DataMember]
        public long pBookingRid { get; set; }

        [DataMember]
        public long pTravelPkgRid { get; set; }

        [DataMember]
        public string pBookingStatus { get; set; }

        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public string pTravelPkgStatus { get; set; }
    }
}
