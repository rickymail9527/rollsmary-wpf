using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    [DataContract]
    public class GetCounterChipTranV2Rp :BaseListRp{
        [DataMember]
        public List<GetCounterChipTranV2Result> wLst { get; set; }
    }
}