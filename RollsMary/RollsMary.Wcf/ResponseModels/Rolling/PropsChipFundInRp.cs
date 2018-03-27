using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    [DataContract]
    public class PropsChipFundInRp : BaseRp {
        [DataMember]
        public int? pRtnCode { get; set; }

        [DataMember]
        public string pErrMessage { get; set; }
    }
}