using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class GetMarkerListForOrderingRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn{ get; set; }

    }
}
