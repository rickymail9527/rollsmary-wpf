using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetBonusPointsLogRt : BaseListRt {

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pStatusA { get; set; }

        [DataMember]
        public bool pIsApprove { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}