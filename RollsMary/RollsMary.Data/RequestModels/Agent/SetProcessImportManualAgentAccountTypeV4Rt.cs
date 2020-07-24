using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class SetProcessImportManualAgentAccountTypeV4Rt : BaseRt {
        [DataMember]
        public bool pIsPreview { get; set; }
        [DataMember]
        public long pUpdBy { get; set; }

        [DataMember]
        public List<AgentAccTypeImportModel> pImportData { get; set; }
    }
}
