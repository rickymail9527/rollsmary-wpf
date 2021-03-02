using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetCustomerLstRt : BaseListRt {

        [DataMember]
        public long? pRowID { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pCustCName { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pIDNo { get; set; }

        [DataMember]
        public string pGroup { get; set; }
    }
}