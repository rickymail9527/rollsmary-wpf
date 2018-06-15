using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class SetAgentMembershipInfoRp : BaseListRp {

        [DataMember]
        public List<SetAgentMembershipInfoResult> wLst { get; set; }
    }
}