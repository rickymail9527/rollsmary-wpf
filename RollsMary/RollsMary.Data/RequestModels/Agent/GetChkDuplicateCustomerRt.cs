using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetChkDuplicateCustomerRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pCustCName { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pTelbCustomerID { get; set; }
    }
}