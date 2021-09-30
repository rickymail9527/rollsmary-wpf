using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetOperateTranCountRp : BaseRp {
        [DataMember]
        public int wCount { get; set; }
    }
}