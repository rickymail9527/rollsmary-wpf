using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {
    [DataContract]
    public class GetAgentCNameRt : BaseRt {

 
        [DataMember]
        public string pAgentCode { get; set; }
        [DataMember]
        public string pAgentCName { get; set; }
    }
}
