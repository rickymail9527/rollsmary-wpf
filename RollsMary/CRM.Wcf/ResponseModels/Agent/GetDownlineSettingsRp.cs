using CRM.Data.DataContext.AgentDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetDownlineSettingsRp : BaseListRp {
        [DataMember]
        public List<GetDownlineSettingsResult> wLst { get; set; }
    }
}