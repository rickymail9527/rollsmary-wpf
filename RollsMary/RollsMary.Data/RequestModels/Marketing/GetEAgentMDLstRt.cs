using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetEAgentMDLstRt : BaseListRt {
        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pCName { get; set; }

        [DataMember]
        public string pAgentCode { get; set; }

        [DataMember]
        public string pTeamName { get; set; }

        [DataMember]
        public string pFollowName { get; set; }

        [DataMember]
        public string pAgentType { get; set; }

        [DataMember]
        public string pMarketLevelType { get; set; }

        [DataMember]
        public string pNationality { get; set; }

        [DataMember]
        public string pSex { get; set; }
        [DataMember]
        public string pIsMDAgent { get; set; }
    }
}

