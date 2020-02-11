using RollsMary.Data.DataContext.EnquiryContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Enquiry {
    [DataContract]
    public class GetSettleItemSetSummary_ByAgentCodeInRp : BaseListRp {
        [DataMember]
        public List<GetSettleItemSetSummary_ByAgentCodeInResult> wLst { get; set; }
    }
}