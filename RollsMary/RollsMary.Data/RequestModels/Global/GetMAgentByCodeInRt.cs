using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels {

    [DataContract]
    public class GetAgentByCodeInRt : BaseRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}