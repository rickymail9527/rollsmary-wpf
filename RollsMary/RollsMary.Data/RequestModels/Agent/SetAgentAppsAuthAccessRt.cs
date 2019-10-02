using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class SetAgentAppsAuthAccessRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pPermissionNames { get; set; }
    }




}
