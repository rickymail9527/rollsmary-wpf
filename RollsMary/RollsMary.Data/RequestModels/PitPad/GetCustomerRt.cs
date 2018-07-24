using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {

    [DataContract]
    public class GetCustomerRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pRollTranNo { get; set; }

        [DataMember]
        public string pCustName { get; set; }

        [DataMember]
        public string pGroup { get; set; }

        [DataMember]
        public System.Nullable<char> pStatus { get; set; }
    }
}