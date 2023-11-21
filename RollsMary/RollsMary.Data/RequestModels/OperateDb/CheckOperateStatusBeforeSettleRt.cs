using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class CheckOperateStatusBeforeSettleRt : BaseRt {
        [DataMember]
        public System.Nullable<long> pOperateTranRID { get; set; }
    }
}
