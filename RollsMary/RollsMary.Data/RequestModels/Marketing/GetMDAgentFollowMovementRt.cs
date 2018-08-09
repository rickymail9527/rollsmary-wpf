using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetMDAgentFollowMovementRt : BaseListRt {
        [DataMember]
        public long pUsrRid { get; set; }

        [DataMember]
        public string pDeptCode { get; set; }


        [DataMember]
        public string pLineGrp { get; set; }


    }
}
