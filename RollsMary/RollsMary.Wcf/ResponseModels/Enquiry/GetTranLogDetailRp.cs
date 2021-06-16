using RollsMary.Data.DataContext.EnquiryContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Enquiry {
    [DataContract]
    public class GetTranLogDetailRp : BaseListRp {

        [DataMember]
        public List<GetTranLogDetailResult> wLst { get; set; }
    }
}