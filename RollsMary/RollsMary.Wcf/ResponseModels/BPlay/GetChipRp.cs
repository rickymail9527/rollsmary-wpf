using RollsMary.Data.DataContext.BPlayDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.BPlay {
    [DataContract]
    public class GetChipRp : BaseListRp {
        [DataMember]
        public List<GetChipResult> wLst { get; set; }
    }
}