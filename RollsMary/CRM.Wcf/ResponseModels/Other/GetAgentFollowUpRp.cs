using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Other {
    [DataContract]
    public class GetAgentFollowUpRp : BaseListRp {
        [DataMember]
        public List<GetAgentFollowUpResult> wLst { get; set; }
    }
}