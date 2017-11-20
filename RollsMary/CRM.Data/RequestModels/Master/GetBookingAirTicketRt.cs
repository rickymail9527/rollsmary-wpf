using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetBookingAirTicketRt : BaseListRt {
        [DataMember]
        public long? pBookingRid { get; set; }
        [DataMember]
        public long? pTravePkgRid { get; set; }
    }
}