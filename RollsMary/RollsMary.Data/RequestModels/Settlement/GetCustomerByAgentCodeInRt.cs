using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetCustomerByAgentCodeInRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pRollTranNo { get; set; }

        [DataMember]
        public string pGroup { get; set; }
    }
}