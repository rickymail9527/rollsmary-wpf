using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetAgentPersonByAgentCodeInLstRp : BaseListRp {
        [DataMember]
        public List<GetAgentPersonByAgentCodeInResult> wLst { get; set; }
    }
}