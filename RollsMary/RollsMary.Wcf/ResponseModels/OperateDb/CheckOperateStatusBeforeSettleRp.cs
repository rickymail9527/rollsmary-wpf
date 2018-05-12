using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class CheckOperateStatusBeforeSettleRp : BaseListRp {
        [DataMember]
        public bool? Result { get; set; }
    }
}