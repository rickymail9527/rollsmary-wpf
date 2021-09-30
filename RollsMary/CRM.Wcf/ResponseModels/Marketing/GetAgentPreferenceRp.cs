using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetAgentPreferenceRp : BaseListRp {
        [DataMember]
        public List<GetAgentPreferenceResult> wLst { get; set; }
    }
}