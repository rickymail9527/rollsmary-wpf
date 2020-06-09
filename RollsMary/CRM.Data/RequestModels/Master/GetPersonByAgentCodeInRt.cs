using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetPersonByAgentCodeInRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
