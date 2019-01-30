using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class SetAgentMembershipInfoRt : BaseListRt {

        [DataMember]
        public List<SetAgentMembershipInfoResult> pLst { get; set; }
        

    }
}