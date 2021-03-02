using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetCheckAllCustomerRp : BaseRp {
        [DataMember]
        public int wRecordCount { get; set; }
    }
}