using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetMthEndFxRateRp : BaseListRp{
        [DataMember]
        public List<GetMthEndFxRateResult> wLst { get; set; }
    }
}