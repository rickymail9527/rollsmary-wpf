using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {
    [DataContract]
    public class GetEasyBetMthEndInfoRt : BaseRt {
        [DataMember]
        public string pYearMth { get; set; }
        [DataMember]
        public long pUpdBy { get; set; }
    }
}
