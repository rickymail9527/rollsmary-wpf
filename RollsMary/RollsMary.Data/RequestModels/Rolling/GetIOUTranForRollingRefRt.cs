using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class GetIOUTranForRollingRefRt : BaseListRt {

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pCardCode { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }
    }
}