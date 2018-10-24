using RollsMary.Data.DataContext.EnquiryContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Enquiry {
    [DataContract]
    public class GetApiAuthTranDtlRp : BaseListRp {
        [DataMember]
        public List<GetApiAuthTranDtlResult> wLst { get; set; }
    }
}