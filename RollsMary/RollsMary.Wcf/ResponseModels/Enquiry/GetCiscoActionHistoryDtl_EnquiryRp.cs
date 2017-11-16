using RollsMary.Data.DataContext.EnquiryContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Enquiry {
    [DataContract]
    public class GetCiscoActionHistoryDtl_EnquiryRp : BaseListRp {
        [DataMember]
        public List<GetCiscoActionHistoryDtl_EnquiryResult> wLst { get; set; }
    }
}