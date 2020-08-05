using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetBlackListImportDtlRt : BaseListRt {
        [DataMember]
        public string pBatchNo { get; set; }

        [DataMember]
        public string pBlackListName { get; set; }

        [DataMember]
        public string pIDNo { get; set; }

    }
}
