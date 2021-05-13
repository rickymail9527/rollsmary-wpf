using RollsMary.Data.DataContext.EnquiryContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Enquiry {
    [DataContract]
    public class GetSMSDtlByIdRp : BaseListRp {
        [DataMember]
        public List<GetSMSDtlByIdResult> wLst { get; set; }
        [DataMember]
        public List<RollsMary.Data.DataContext.SUNERP.EnquiryContext.GetSMSDtlByIdResult> wLst_Sunerp { get; set; }
    }
}