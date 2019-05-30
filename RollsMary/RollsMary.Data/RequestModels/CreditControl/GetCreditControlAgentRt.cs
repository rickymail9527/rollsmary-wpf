using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetCreditControlAgentRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}