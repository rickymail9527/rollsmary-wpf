using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {

    [DataContract]
    public class GetShowTicketBookingDetailsByPkgIdRt : BaseListRt {

        [DataMember]
        public long pwTravelPackageId { get; set; }

        [DataMember]
        public string pwBookingStatus { get; set; }

        [DataMember]
        public string pwTravelPackageStatus { get; set; }
    }
}
