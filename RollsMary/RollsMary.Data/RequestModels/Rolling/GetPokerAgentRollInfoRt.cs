using System;
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Rolling {
    [DataContract]
    public class GetPokerAgentRollInfoRt : BaseListRt {
        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public DateTime? pDate { get; set; }

        [DataMember]
        public string pShift { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pCounterChipCode { get; set; }
    }
}
