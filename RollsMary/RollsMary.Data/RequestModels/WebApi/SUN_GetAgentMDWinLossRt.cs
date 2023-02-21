using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_GetAgentMDWinLossRt {
        [DataMember]
        public string agent_codein { get; set; }


        [DataMember]
        public string showsublevel { get; set; }


    }
}
