using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetEAgentMDInfoRt : BaseRt {

        [DataMember]
        public long? RowID { get; set; }

        [DataMember]
        public string AgentCodeIn { get; set; }

        [DataMember]
        public string IDNo { get; set; }

        [DataMember]
        public string IsNew { get; set; }
    }
}
