using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {
    [DataContract]
    public class GetAgentFollowRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public long pDeptRid { get; set; }
        [DataMember]
        public string pLineGrp { get; set; }
        [DataMember]
        public char pStatus { get; set; }
        [DataMember]
        public int pPageNum { get; set; }
        [DataMember]
        public int pPageSize { get; set; }
    }
}
