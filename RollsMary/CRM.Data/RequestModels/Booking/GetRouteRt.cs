using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetRouteRt : BaseListRt {
        [DataMember]
        public string pwRouteFrom { get; set; }

        [DataMember]
        public string pwRouteTo { get; set; }

        [DataMember]
        public string pwVehicle { get; set; }

        [DataMember]
        public string pwLangCd { get; set; }

        [DataMember]
        public string pwStatus { get; set; }

    }

}
