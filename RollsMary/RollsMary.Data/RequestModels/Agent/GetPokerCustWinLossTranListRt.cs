using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetPokerCustWinLossTranListRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public System.DateTime? pStartDate { get; set; }

        [DataMember]
        public System.DateTime? pEndDate { get; set; }

    }
}
