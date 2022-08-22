using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class CheckAgentAccAppFormVisibilityRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}