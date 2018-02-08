using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {

    [DataContract]
    public class GetBookingTravelPackageRt : BaseListRt {

        [DataMember]
        public long pwBookingId { get; set; }

        [DataMember]
        public string pwBookingStatus { get; set; }
    }
}
