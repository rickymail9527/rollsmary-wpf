using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class SetAgentRequestSetRp : BaseListRp {
        [DataMember]
        public List<SetAgentRequestSetResult> wLst { get; set; }
    }
}