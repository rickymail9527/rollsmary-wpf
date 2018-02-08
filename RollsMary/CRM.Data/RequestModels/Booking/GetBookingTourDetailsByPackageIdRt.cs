using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {

    [DataContract]
    public class GetBookingTourDetailsByPackageIdRt : BaseListRt {

        [DataMember]
        public long pwTravelPackageId { get; set; }

        [DataMember]
        public string pwBookingStatus { get; set; }

        [DataMember]
        public char pwStatus { get; set; }

        [DataMember]
        public string pwTravelPackageStatus { get; set; }

        [DataMember]
        public long  @pwBookingRefRid { get; set; }
    }
}
