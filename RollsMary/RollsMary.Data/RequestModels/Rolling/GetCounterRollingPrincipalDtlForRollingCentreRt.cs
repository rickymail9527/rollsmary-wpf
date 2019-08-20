using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class GetCounterRollingPrincipalDtlForRollingCentreRt : BaseListRt {

        [DataMember]
        public string pBatchGuid { get; set; }

        [DataMember]
        public string pTranNo { get; set; }
    }
}