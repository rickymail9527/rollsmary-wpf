using RollsMary.Data.DataContext.SUNERP.BPlaytContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.BPlay {
    [DataContract]
    public class CheckCanBPlayMaxRatioRp : BaseListRp {
        [DataMember]
        public List<CheckCanBPlayMaxRatioResult> wLst { get; set; }
    }
}