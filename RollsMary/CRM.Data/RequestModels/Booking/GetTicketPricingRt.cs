using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetTicketPricingRt : BaseListRt {
        [DataMember]
        public char ? wStatus { get; set; }

        [DataMember]
        public string wVehicleType { get; set; }

        [DataMember]
        public string pwLangCd { get; set; }

        [DataMember]
        public long? pwRouteRid { get; set; }
        [DataMember]
        public string pwTicketType { get; set; }

        [DataMember]
        public string pwTravelClassCd { get; set; }
    }

}
