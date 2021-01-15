using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetAgentPreferenceByRefTableRp : BaseListRp {
        [DataMember]
        public List<GetAgentPreferenceByRefTableResult> wLst { get; set; }
    }
}