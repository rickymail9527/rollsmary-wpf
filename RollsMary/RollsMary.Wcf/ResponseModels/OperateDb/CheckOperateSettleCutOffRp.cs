using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {

    [DataContract]
    public class CheckOperateSettleCutOffRp : BaseRp {
        [DataMember]
        public bool wReturn { get; set; }
    }
}