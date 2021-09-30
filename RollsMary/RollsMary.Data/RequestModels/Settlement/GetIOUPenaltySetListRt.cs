using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetIOUPenaltySetListRt : BaseListRt {

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pShareGroup { get; set; }

        [DataMember]
        public string pAgentCodeIn_Share { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pCompLocationGrp { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pRollSource { get; set; }

        [DataMember]
        public char pIncludeOutLineGrp { get; set; }
    }
}