using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.AgentContext;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetUsrSMSGroupSetRp : BaseListRp {

        [DataMember]
        public List<GetUsrSMSGroupSetResult> wLst { get; set; }
    }
}