using RollsMary.Data.DataContext.SUNERP.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {
    [DataContract]
    public class GetPokerTranCentreCountRp : BaseListRp {
        [DataMember]
        public List<GetPokerTranCentreCountResult> wLst { get; set; }
    }
}