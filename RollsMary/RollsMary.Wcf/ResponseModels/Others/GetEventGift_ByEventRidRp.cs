using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class GetEventGift_ByEventRidRp : BaseListRp {
        [DataMember]
        public List<GetEventGift_ByEventRidResult> wLst { get; set; }
    }
}