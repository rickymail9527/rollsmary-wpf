using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetCreditControlAgentContactPersonRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}