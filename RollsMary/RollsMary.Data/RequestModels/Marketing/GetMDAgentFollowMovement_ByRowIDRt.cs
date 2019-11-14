using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetMDAgentFollowMovement_ByRowIDRt : BaseListRt {
        [DataMember]
        public long pAgentFollowMovementRid { get; set; }
        [DataMember]
        public long pUsrRid { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }


    }
}
