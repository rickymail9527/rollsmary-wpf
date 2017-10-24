using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {
    [DataContract]
    public class GetGroupMarkerSettleRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }
    }
}
