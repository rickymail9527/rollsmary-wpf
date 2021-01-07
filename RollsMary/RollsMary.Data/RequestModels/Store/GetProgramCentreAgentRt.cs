using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {
    [DataContract]
    public class GetProgramCentreAgentRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
