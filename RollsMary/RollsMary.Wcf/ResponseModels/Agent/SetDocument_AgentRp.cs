using RollsMary.Data.DataContext.AgentContext;
using System.Runtime.Serialization;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class SetDocument_AgentRp : BaseListRp {

        [DataMember]
        public List<SetDocumentResult> wLst { get; set; }
    }
}