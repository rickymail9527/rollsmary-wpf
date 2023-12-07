using RollsMary.Data.DataContext.BPlayDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.BPlay {
    [DataContract]
    public class GetBPlayTranCommRateHistoryLstRp : BaseListRp {
        [DataMember]
        public List<GetBPlayTranCommRateHistoryLstResult> wLst { get; set; }
    }
}