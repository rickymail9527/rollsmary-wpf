using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetRollTranDtlByOperateTranDtlRIDRt : BaseRt {
        [DataMember]
        public string pOperateTranRefNo { get; set; }
    }
}
