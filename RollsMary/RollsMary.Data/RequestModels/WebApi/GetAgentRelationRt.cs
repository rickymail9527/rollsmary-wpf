using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    public class GetAgentRelationRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public char? pOtherAgent { get; set; }
    }
}
