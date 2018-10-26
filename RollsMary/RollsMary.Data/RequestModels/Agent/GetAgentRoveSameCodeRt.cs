using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetAgentRoveSameCodeRt : BaseRt {

        [DataMember]
        public string pAgentCodeOld { get; set; }
    }
}