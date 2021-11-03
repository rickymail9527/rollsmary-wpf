using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetRollingByYearMthRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public int? pCompNo { get; set; }
        [DataMember]
        public string pLocationGrp { get; set; }
        [DataMember]
        public string pYearMth { get; set; }
        [DataMember]
        public string pChipCode { get; set; }
        [DataMember]
        public string pCurrCode { get; set; }
        [DataMember]
        public string pShowType { get; set; }
        [DataMember]
        public string pShowSubLevel { get; set; }
        [DataMember]
        public string pIncludeProgramRolling { get; set; }
        [DataMember]
        public string pWithHiddenPlay { get; set; }

    }
}
