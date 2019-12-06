using CRM.Data.DataContext.AgentDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Agent {
    [DataContract]
    public class SetAlterationOfShareRt : BaseListRt {

        [DataMember]
        public List<SetAlterationOfShareResult> pLst { get; set; }
    }
}
