using RollsMary.Data.DataContext.StoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class GetRollTranForGroupMarkerInfoRp : BaseListRp {
        [DataMember]
        public List<GetRollTranForGroupMarkerInfoResult> wLst { get; set; }
    }
}