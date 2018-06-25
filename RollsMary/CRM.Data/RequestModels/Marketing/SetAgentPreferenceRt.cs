using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class SetAgentPreferenceRt : BaseListRt {
        [DataMember]
        public List<GetAgentPreferenceByRefTableResult> pLst { get; set; }
    }
}
