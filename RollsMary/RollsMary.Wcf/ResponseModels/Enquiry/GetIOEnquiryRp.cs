using RollsMary.Data.DataContext.EnquiryContext;
using System.Runtime.Serialization;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.Enquiry {
    [DataContract]
    public class GetIOEnquiryRp : BaseListRp {
        [DataMember]
        public List<GetIOEnquiryResult> wLst { get; set; }
    }
}