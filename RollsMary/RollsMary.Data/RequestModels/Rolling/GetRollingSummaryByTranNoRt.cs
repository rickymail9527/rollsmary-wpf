using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {
    [DataContract]
    public class GetRollingSummaryByTranNoRt : BaseListRt {
        [DataMember]
        public string pTranNo { get; set; }

        [DataMember]
        public string pBatchGuid { get; set; }

    }
}
