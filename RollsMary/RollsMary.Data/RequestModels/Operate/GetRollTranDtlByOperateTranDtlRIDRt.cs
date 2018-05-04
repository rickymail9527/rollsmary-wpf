using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Operate {

    [DataContract]
    public class GetRollTranDtlByOperateTranDtlRIDRt : BaseRt {
        [DataMember]
        public long pOperateTranDtlRID { get; set; }
    }
}
