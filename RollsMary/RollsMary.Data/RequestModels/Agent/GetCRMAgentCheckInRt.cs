using System.Runtime.Serialization;
using RollsMary.Share.Models;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetCRMAgentCheckInRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
