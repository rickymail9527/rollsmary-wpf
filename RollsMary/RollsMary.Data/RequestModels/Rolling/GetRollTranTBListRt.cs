using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class GetRollTranTBListRt : BaseListRt {

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pCust_TB { get; set; }
    }
}