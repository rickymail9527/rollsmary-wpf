using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class SetMthEndFxRateRp : BaseListRp{
        [DataMember]
        public List<SetMthEndFxRateResult> wLst { get; set; }
    }
}