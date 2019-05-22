using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetCreditControlAgentListByFilterSetRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public char pShowSubsidiary { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

    }
}