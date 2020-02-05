using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {
    [DataContract]
    public class GetProgramCentreAgentRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
