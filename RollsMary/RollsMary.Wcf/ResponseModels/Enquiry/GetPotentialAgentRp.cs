using RollsMary.Data.DataContext.EnquiryContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Enquiry {
    [DataContract]
    public class GetPotentialAgentRp : BaseListRp{
        [DataMember]
        public List<GetPotentialAgentResult> wLst { get; set; }
    }
}