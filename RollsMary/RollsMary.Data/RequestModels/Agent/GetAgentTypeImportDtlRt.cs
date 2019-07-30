using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetAgentTypeImportDtlRt : BaseListRt {

        [DataMember]
        public string pBatchNo { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pAgentType_New { get; set; }


    }
}
