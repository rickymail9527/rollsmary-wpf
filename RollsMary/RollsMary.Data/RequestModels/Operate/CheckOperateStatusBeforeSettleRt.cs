using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Operate {

    [DataContract]
    public class CheckOperateStatusBeforeSettleRt : BaseRt {

        [DataMember]
        public System.Nullable<long> pOperateRID { get; set; }
    }
}