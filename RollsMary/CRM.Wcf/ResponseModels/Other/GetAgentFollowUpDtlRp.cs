using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Other {
    [DataContract]
    public class GetAgentFollowUpDtlRp : BaseListRp {
        [DataMember]
        public List<GetAgentFollowUpDtlResult> wLst { get; set; }
    }
}