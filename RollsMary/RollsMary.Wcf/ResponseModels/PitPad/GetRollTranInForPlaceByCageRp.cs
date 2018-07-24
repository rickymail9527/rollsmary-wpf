using RollsMary.Data.DataContext.PitPadContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class GetRollTranInForPlaceByCageRp : BaseListRp {

        [DataMember]
        public List<GetRollTranInForPlaceByCageResult> wLst { get; set; }
    }
}