using RollsMary.Data.DataContext.PitPadContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.PitPad {
    [DataContract]
    public class GetRollTranInForPlaceByCageV2Rp : BaseListRp {
        [DataMember]
        public List<GetRollTranInForPlaceByCageV2Result> wLst { get; set; }
    }
}