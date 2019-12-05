using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetCreditControlTmpCredit_ByAgentCodeInRt : BaseListRt {
        
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public char pIsAll { get; set; }
    }
}