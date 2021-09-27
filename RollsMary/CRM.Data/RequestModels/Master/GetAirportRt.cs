using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetAirportRt : BaseListRt {
        [DataMember]
        public string pCode { get; set; }

        [DataMember]
        public string pCName { get; set; }

        [DataMember]
        public string pEName { get; set; }

        [DataMember]
        public string pCity { get; set; }

        [DataMember]
        public char? pStatus { get; set; }

        [DataMember]
        public string pLangcd { get; set; }
    }

}
