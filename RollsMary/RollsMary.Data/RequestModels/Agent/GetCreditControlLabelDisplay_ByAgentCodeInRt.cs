using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetCreditControlLabelDisplay_ByAgentCodeInRt : BaseRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

    }
}