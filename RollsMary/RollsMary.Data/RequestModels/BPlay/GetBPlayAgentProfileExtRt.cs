using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.BPlay {

    [DataContract]
    public class GetBPlayAgentProfileExtRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
