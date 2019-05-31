using RollsMary.Data.DataContext.EnquiryContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Enquiry {
    [DataContract]
    public class GetRollEnqRp : BaseListRp {
        [DataMember]
        public List<GetRollEnqResult> wLst { get; set; }
    }
}