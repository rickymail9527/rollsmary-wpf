using RollsMary.Data.DataContext.SUNERP.BPlaytContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.BPlay {
    [DataContract]
    public class GetBlackListInfoByMatchKeyV2Rp : BaseListRp {
        [DataMember]
        public List<GetBlackListInfoByMatchKeyV2Result> wLst { get; set; }
    }
}