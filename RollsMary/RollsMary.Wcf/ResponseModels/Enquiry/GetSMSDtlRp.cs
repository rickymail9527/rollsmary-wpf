using RollsMary.Data.DataContext.EnquiryContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Enquiry {
    [DataContract]
    public class GetSMSDtlRp : BaseListRp{
        [DataMember]
        public List<GetSMSDtlResult> wLst { get; set; }

    }
}