using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Other {

    [DataContract]
    public class GetAgentAuthList_ByAgentCodeRp : BaseListRp {

        [DataMember]
        public List<GetAgentAuthList_ByAgentCode_OtherResult> wLst { get; set; }
    }
}