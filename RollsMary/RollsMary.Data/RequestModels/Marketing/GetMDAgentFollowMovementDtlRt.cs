using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetMDAgentFollowMovementDtlRt : BaseListRt {
        [DataMember]
        public long pAgentFollowTranRid { get; set; }
        [DataMember]
        public long pUsrRid { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pIsOnlyAgentFollowMovementDtl { get; set; }


    }
}
