using RollsMary.Data.DataContext.EnquiryContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Enquiry {
    [DataContract]
    public class GetEnquiryTranLogRp : BaseListRp {
        [DataMember]
        public List<GetEnquiryTranLogResult> wLst { get; set; }
    }
}