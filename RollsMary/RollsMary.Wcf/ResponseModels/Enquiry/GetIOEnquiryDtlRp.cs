using RollsMary.Data.DataContext.EnquiryContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Enquiry {
    [DataContract]
    public class GetIOEnquiryDtlRp : BaseListRp {
        [DataMember]
        public List<GetIOEnquiryDtlResult> wLst { get; set; }
    }
}