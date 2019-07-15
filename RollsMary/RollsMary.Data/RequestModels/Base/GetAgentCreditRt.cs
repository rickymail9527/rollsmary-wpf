using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetAgentCreditRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}