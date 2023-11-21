using RollsMary.Data.DataContext.EnquiryContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Enquiry {
    [DataContract]
    public class GetSMSRp : BaseListRp{
        [DataMember]
        public List<GetSMSResult> wLst { get; set; }
    }
}