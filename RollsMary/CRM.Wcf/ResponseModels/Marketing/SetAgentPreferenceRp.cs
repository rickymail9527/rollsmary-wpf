using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class SetAgentPreferenceRp : BaseListRp {
        [DataMember]
        public List<SetAgentPreferenceResult> wLst { get; set; }
    }
}