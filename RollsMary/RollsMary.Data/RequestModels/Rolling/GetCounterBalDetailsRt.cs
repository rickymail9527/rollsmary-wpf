using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class GetCounterBalDetailsRt : BaseListRt {

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pCounterChipCode { get; set; }

        [DataMember]
        public string pShowType { get; set; }
    }
}