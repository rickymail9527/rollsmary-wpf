using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Operate {

    [DataContract]
    public class CheckOperateStatusBeforeSettleRp : BaseRp {

        [DataMember]
        public bool? Result { get; set; }
    }
}