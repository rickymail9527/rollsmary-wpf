using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetCreditControlAgentFollowRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public long pDeptRid { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public char? pStatus { get; set; }
    }
}
