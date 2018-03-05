using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetAgentFollowDtlRt : BaseRt {

        [DataMember]
        public long pAgentFollowRid { get; set; }

        [DataMember]
        public char pStatus { get; set; }
    }
}