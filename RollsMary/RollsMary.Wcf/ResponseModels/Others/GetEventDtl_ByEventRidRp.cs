using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class GetEventDtl_ByEventRidRp : BaseListRp {
        [DataMember]
        public List<GetEventDtl_ByEventRidResult> wLst { get; set; }
    }
}