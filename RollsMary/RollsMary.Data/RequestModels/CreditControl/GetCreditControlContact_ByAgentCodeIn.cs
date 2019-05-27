using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetCreditControlContact_ByAgentCodeInRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}