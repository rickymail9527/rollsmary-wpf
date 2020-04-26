

using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {

    [DataContract]
    public class SetLinkEAgentMDRt : BaseRt {

        [DataMember]
        public string AgentCodeIn { get; set; }

        [DataMember]
        public string IDNo { get; set; }

        [DataMember]
        public string TryRun { get; set; }
    }
}
