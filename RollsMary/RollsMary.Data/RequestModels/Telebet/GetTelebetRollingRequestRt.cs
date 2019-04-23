using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    public class GetTelebetRollingRequestRt : BaseListRt {
        [DataMember]
        public int pCompno { get; set; }
        [DataMember]
        public string pCageCodeIn { get; set; }
        [DataMember]
        public string pChipCode { get; set; }
        [DataMember]
        public string pCurrCode { get; set; }
    }
}
