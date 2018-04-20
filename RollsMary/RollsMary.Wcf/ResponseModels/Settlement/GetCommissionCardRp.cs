using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetCommissionCardRp : BaseRp {
        [DataMember]
        public bool wHasCard { get; set; }
    }
}