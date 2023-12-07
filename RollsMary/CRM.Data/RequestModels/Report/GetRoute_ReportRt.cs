using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Report {
    [DataContract]
    public class GetRoute_ReportRt : BaseListRt {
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
