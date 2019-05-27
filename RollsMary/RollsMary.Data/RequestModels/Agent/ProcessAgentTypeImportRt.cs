using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class ProcessAgentTypeImportRt : BaseRt {

        [DataMember]
        public List<AgentIdentifyUpdateModel> pData { get; set; }

        [DataMember]
        public string pTryRun { get; set; }


    }
}
