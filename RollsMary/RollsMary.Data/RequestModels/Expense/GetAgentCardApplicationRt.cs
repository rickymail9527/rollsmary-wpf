using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Expense {

    [DataContract]
    public class GetAgentCardApplicationRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pHolderName { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pApplicationType { get; set; }
    }
}