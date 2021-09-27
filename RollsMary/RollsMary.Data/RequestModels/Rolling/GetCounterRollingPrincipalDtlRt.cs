using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class GetCounterRollingPrincipalDtlRt : BaseListRt {

        [DataMember]
        public string pTranNo { get; set; }
    }
}