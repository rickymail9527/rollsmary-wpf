using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {

    [DataContract]
    public class GetHotelBookingRequestDetailsByPkgIdRt : BaseListRt {

        [DataMember]
        public long pwCounterRid { get; set; }

        [DataMember]
        public long pwTravelPackageId { get; set; }

        [DataMember]
        public string pwHotelStatus { get; set; }

        [DataMember]
        public string pwTravelPackageStatus { get; set; }
    }
}
