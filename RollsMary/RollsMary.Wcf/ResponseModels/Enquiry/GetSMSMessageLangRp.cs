using RollsMary.Data.DataContext.EnquiryContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Enquiry {
    [DataContract]
    public class GetSMSMessageLangRp: BaseListRp {
        [DataMember]
        public List<GetSMSMessageLangResult> wLst { get; set; }
    }
}