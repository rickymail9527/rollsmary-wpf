using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {

    [DataContract]
    public class GetOperateTranSettleRt : BaseRt {

        [DataMember]
        public long pOperateTranRID { get; set; }
    }
}