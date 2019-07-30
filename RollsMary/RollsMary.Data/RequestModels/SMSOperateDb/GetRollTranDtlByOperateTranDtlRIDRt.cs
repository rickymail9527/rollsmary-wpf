using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {

    [DataContract]
    public class GetRollTranDtlByOperateTranDtlRIDRt : BaseRt {
        [DataMember]
        public long pOperateTranDtlRID { get; set; }
    }
}
