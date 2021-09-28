using RollsMary.Data.DataContext.BPlayDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.BPlay {

    [DataContract]
    public class GetBPlayTranSettleRp : BaseListRp {

        [DataMember]
        public List<GetBPlayTranSettleResult> wLst { get; set; }
    }
}