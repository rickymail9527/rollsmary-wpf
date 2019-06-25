using RollsMary.Data.DataContext.CRMDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {
    public class GetCRMReqBookingQtyRp : BaseRp {
        [DataMember]
        public List<GetReqBookingQtyResult> wLst { get; set; }
    }
}