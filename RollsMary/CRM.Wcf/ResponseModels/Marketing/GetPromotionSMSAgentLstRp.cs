using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetPromotionSMSAgentLstRp : BaseListRp {
        [DataMember]
        public List<GetPromotionSMSAgentLstResult> wLst { get; set; }
    }
}