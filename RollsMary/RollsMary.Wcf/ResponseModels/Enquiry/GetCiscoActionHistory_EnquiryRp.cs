using RollsMary.Data.DataContext.EnquiryContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Enquiry {
    [DataContract]
    public class GetCiscoActionHistory_EnquiryRp : BaseListRp {
        [DataMember]
        public List<GetCiscoActionHistory_EnquiryResult> wLst { get; set; }
    }
}