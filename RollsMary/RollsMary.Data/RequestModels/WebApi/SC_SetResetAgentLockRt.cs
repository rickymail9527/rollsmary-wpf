using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SC_SetResetAgentLockRt : BaseRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string agent_codein_auth { get; set; }
    }
}