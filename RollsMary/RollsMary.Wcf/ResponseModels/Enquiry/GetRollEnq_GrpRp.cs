using RollsMary.Data.DataContext.EnquiryContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Enquiry {
    [DataContract]
    public class GetRollEnq_GrpRp : BaseListRp {
        [DataMember]
        public List<GetRollEnq_GrpResult> wLst { get; set; }
    }
}