using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetAgentSummary_MDBossRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

    }
}