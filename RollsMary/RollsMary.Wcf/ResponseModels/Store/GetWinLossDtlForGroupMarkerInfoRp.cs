using RollsMary.Data.DataContext.StoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class GetWinLossDtlForGroupMarkerInfoRp : BaseListRp {
        [DataMember]
        public List<GetWinLossDtlForGroupMarkerInfoResult> wLst { get; set; }
    }
}