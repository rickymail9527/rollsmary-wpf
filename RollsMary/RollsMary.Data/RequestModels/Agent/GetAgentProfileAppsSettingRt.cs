using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetAgentProfileAppsSettingRt : BaseRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

    }
}
