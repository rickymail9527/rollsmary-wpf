using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class SetProcessAgentStatusChangeSMSRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public long? pUpdBy { get; set; }
        [DataMember]
        public long? pAuthBy { get; set; }
    }
}
