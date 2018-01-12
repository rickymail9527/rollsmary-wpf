using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {

    [DataContract]
    public class GetAirTicketDetailsByPackageIdRt : BaseListRt {

        [DataMember]
        public long pwTravelPackageId { get; set; }

        [DataMember]
        public string pBookingStatus { get; set; }

        [DataMember]
        public string pwTravelPackageStatus { get; set; }
    }
}
