using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class GetEventGift_ByEventDtlRidRp : BaseListRp {
        [DataMember]
        public List<GetEventGift_ByEventDtlRidResult> wLst { get; set; }
    }
}