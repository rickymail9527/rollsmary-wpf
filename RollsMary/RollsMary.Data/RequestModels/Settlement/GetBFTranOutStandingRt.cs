using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetBFTranOutStandingRt : BaseRt {

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pItemGrp { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pPointType { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }
    }
}