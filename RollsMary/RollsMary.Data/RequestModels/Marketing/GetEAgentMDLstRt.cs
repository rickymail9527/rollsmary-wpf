using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetEAgentMDLstRt : BaseListRt {
        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pAgentCName { get; set; }

        [DataMember]
        public long pTeamRid { get; set; }

        [DataMember]
        public long pUsrRid { get; set; }

        [DataMember]
        public string pIDNo { get; set; }

        [DataMember]
        public string pIsAgent { get; set; }


    }
}

