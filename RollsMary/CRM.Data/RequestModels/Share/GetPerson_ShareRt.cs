using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetPerson_ShareRt : BaseListRt {
        [DataMember]
        public string pwAgentCodeIn { get; set; }

        [DataMember]
        public string pwCName { get; set; }

        [DataMember]
        public string pwRole { get; set; }

        [DataMember]
        public char? pwStatus { get; set; }

        [DataMember]
        public string pwLangCd { get; set; }

        [DataMember]
        public bool pwIsCompanyAgentCode { get; set; }

        [DataMember]
        public string pwAgentCode { get; set; }
    }

}