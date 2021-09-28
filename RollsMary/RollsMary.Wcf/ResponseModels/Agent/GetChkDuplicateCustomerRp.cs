using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetChkDuplicateCustomerRp : BaseRp {
        [DataMember]
        public int wRecordCount { get; set; }
    }
}