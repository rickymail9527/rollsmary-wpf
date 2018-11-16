using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class GetAgentAuthByCodeInRt : BaseRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pType { get; set; }
    }
}