using CRM.Data.DataContext.AgentDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetUsers_ByDeptRp : BaseListRp {

        [DataMember]
        public List<GetUsers_ByDept_AgentResult> wLst { get; set; }
    }
}