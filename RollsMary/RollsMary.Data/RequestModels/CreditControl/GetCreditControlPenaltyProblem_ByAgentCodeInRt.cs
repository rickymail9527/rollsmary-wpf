using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetCreditControlPenaltyProblem_ByAgentCodeInRt : BaseListRt {
        
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public char pIsAll { get; set; }
    }
}