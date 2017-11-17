using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetPersonRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pCName { get; set; }

        [DataMember]
        public string pEName { get; set; }

        [DataMember]
        public string pEnglishPinyin { get; set; }

        [DataMember]
        public string pIDNo { get; set; }

        [DataMember]
        public string pRole { get; set; }

        [DataMember]
        public char? pStatus { get; set; }

        [DataMember]
        public string pSort { get; set; }

        [DataMember]
        public string pLangCd { get; set; }

        [DataMember]
        public bool pwIsCompanyAgentCode { get; set; }

        [DataMember]
        public string pwAgentCode { get; set; }
    }

}