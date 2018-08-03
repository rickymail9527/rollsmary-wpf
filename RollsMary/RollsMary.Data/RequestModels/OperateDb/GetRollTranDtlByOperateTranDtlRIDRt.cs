using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {

    [DataContract]
    public class GetRollTranDtlByOperateTranDtlRIDRt : BaseRt {
        [DataMember]
        public string pOperateTranRefNo { get; set; }
    }
}
