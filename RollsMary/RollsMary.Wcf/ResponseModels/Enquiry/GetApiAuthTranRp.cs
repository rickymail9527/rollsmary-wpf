using RollsMary.Data.DataContext.EnquiryContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Enquiry {
    [DataContract]
    public class GetApiAuthTranRp : BaseListRp {
        [DataMember]
        public List<GetApiAuthTranResult> wLst { get; set; }
    }
}