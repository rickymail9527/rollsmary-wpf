using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetBlackListImportLstRt : BaseListRt {

        [DataMember]
        public string pBatchNo { get; set; }

    }
}
