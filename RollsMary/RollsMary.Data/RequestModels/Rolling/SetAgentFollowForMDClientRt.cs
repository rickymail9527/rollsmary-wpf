using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {
    [DataContract]
    public class SetAgentFollowForMDClientRt : BaseRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }

    }
}
