using RollsMary.Data.DataContext.BPlayDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.BPlay {
    public class GetRollTypeRp : BaseListRp {
        [DataMember]
        public List<GetRollTypeResult> wLst { get; set; }
    }
}