using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Other {

    [DataContract]
    public class SetAgentFollowUpDtlRp : BaseListRp {

        [DataMember]
        public List<SetAgentFollowUpDtlResult> wLst { get; set; }
    }
}