using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class SendTelbAgentResetWebPasswordSMSRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
