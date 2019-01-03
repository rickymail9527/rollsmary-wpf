using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetCustomerAgentCodeInRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pCustCName { get; set; }
    }
}