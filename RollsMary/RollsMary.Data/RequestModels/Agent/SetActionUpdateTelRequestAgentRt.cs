using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class SetActionUpdateTelRequestAgentRt : BaseRt {
        [DataMember]
        public string pGuid { get; set; }
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public long? pUpdBy { get; set; }
    }
}