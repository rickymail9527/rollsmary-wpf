using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class GetSettlePeriod_ByYearMth_WebApiRt : BaseRt {
        [DataMember]
        public string pFYearMth { get; set; }
        [DataMember]
        public string pTYearMth { get; set; }
    }
}
