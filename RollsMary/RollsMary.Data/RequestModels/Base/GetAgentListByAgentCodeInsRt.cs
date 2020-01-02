using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetAgentListByAgentCodeInsRt {
        [DataMember]
        public string pAgentCodeIns { get; set; }
    }
}