using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetRouteLstRt : BaseListRt {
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
