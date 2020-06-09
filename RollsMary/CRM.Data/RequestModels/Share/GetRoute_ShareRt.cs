using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetRoute_ShareRt : BaseListRt {
        [DataMember]
        public string pRouteFrom { get; set; }

        [DataMember]
        public string pRouteTo { get; set; }

        [DataMember]
        public string pVehicle { get; set; }

        [DataMember]
        public string pLangCd { get; set; }

        [DataMember]
        public string pStatus { get; set; }
    }
}
