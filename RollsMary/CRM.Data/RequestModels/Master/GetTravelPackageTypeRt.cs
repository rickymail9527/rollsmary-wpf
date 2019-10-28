using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetTravelPackageTypeRt : BaseListRt {
        [DataMember]
        public string pLangcd { get; set; }

        [DataMember]
        public char? pStatus { get; set; }

        [DataMember]
        public string pCode { get; set; }

        [DataMember]
        public string pName { get; set; }

    }
}
