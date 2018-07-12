

using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {
    public class GetRollingCentreAgentInfoRt : BaseListRt {

        [DataMember]
        public int pCompNo { get; set; }
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pBatchGuid { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public char pStatus { get; set; }





    }
}

