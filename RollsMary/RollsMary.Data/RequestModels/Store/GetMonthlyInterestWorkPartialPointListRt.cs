using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {

    [DataContract]
    public class GetMonthlyInterestWorkPartialPointListRt : BaseListRt {

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pAction { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

    }
}