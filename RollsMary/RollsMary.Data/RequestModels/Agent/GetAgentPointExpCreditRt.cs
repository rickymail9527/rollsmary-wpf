using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetAgentPointExpCreditRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
