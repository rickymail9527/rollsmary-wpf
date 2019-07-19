using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class OP_GetSettlePeriodByYearMthRt : BaseRt {
        [DataMember]
        public string pYearMth { get; set; }
    }
}
