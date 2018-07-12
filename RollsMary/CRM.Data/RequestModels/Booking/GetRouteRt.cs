using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetRouteRt : BaseListRt {
        [DataMember]
        public string pRouteFrom { get; set; }

        [DataMember]
        public string pRouteTo { get; set; }

        [DataMember]
        public string pVehicle { get; set; }

        [DataMember]
        public string pStatus { get; set; }

    }

}
