using RollsMary.Data.DataContext.SUNERP.StoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;
namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class GetBlackListInfoByMatchKeyV2Rp : BaseListRp {
        [DataMember]
        public List<GetBlackListInfoByMatchKeyV2Result> wLst { get; set; }
    }
}