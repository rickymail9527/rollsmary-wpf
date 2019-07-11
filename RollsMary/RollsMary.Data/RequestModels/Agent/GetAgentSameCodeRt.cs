using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetAgentSameCodeRt : BaseRt {

        [DataMember]
        public string pAgentCode { get; set; }

        [DataMember]
        public string pAgentCodeOld { get; set; }
    }
}