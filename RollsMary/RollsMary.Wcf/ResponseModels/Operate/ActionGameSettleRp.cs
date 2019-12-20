using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Operate {

    [DataContract]
    public class ActionGameSettleRp : BaseRp {

        [DataMember]
        public bool IsSuccess { get; set; }
    }
}