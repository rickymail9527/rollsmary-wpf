using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetAgentSummary_HoldChipAmtByCurrCodeRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pYear { get; set; }

        [DataMember]
        public string pMonth { get; set; }

        [DataMember]
        public string pCardCodeIn { get; set; }

        [DataMember]
        public string pShowCommDrink { get; set; }

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }
    }
}