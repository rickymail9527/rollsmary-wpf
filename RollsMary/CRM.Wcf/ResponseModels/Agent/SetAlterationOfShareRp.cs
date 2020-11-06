using CRM.Data.DataContext.AgentDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Agent {

    [DataContract]
    public class SetAlterationOfShareRp : BaseListRp {

        [DataMember]
        public List<SetAlterationOfShareResult> wLst { get; set; }
    }
}