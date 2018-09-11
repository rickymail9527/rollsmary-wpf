using CRM.Data.DataContext.AgentDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAlterationOfShareRp : BaseListRp {
        [DataMember]
        public List<GetAlterationOfShareResult> wLst { get; set; }
    }
}