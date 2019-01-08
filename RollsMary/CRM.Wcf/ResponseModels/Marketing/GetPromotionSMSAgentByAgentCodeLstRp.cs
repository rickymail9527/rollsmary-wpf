using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetPromotionSMSAgentByAgentCodeLstRp : BaseListRp {
        [DataMember]
        public List<GetPromotionSMSAgentByAgentCodeLstResult> wLst { get; set; }
    }
}