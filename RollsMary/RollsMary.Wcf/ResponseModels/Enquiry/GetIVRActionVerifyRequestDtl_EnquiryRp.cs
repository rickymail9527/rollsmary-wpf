using RollsMary.Data.DataContext.EnquiryContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.Enquiry {
    [DataContract]
    public class GetIVRActionVerifyRequestDtl_EnquiryRp: BaseListRp {
        [DataMember]
        public List<GetIVRActionVerifyRequestDtl_EnquiryResult> wLst { get; set; }
    }
}