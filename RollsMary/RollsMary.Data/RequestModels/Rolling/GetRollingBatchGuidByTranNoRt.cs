using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {
    public class GetRollingBatchGuidByTranNoRt : BaseListRt {
        [DataMember]
        public string pTranNo { get; set; }

        [DataMember]
        public string pType { get; set; }





    }
}

