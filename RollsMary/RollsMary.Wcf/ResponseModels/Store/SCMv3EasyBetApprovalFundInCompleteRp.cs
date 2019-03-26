using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class SCMv3EasyBetApprovalFundInCompleteRp : BaseRp {
        [DataMember]
        public string UUID { get; set; }
    }
}