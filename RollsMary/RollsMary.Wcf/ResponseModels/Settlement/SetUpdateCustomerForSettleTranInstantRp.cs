using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class SetUpdateCustomerForSettleTranInstantRp : BaseRp {
        [DataMember]
        public long wNewRow { get; set; }
    }
}