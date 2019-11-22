using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    [DataContract]
    public class GetCounterChipTranRp :BaseListRp{
        [DataMember]
        public List<GetCounterChipTranResult> wLst { get; set; }
    }
}