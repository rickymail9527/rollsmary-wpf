using System.Runtime.Serialization;
using RollsMary.Share.Models;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetAgentRelationRt : BaseRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public char pOtherAgent { get; set; }
    }
}