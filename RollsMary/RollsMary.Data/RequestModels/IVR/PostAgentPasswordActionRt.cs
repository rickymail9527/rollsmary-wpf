using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.IVR {

    [DataContract]
    public class PostAgentPasswordActionRt {

        [DataMember]
        public bool pSC_ON_OFF { get; set; }

        [DataMember]
        public string pAgentCode { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pAgentCodeIn_Auth { get; set; }

        [DataMember]
        public string pRequestAgentCodeIn { get; set; }

        [DataMember]
        public string pCName { get; set; }

        [DataMember]
        public string pTelNo { get; set; }

        [DataMember]
        public string pCountryCode { get; set; }

        [DataMember]
        public string pExtIn { get; set; }

        [DataMember]
        public string pExtOut { get; set; }

        [DataMember]
        public string pAction { get; set; }

        [DataMember]
        public string pGuid { get; set; }

        [DataMember]
        public string pVerifyDigits { get; set; }

        [DataMember]
        public string pDevice { get; set; }

        [DataMember]
        public string pAccountType { get; set; }

        [DataMember]
        public string pLanguage { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }
    }
}