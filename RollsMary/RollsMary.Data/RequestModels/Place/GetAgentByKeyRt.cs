using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {

    [DataContract]
    public class GetAgentByKeyRt : BaseRt {

        [DataMember]
        public long? RowID { get; set; }

        [DataMember]
        public string AgentCodeIn { get; set; }
    }
}