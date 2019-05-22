using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    public class GetAgentAccountTypeTranV2LstRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
