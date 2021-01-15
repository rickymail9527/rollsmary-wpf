using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {

    [DataContract]
    public class GetUsrSMSTel_ByAgentCodeInRt : BaseRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
