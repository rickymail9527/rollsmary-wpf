using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class GetCompWinLossTranRatioRt : BaseListRt {

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pCode { get; set; }

        [DataMember]
        public string pYearMth { get; set; }
    }
}
