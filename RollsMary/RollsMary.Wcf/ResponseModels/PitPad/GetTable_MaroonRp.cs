using RollsMary.Data.DataContext.PitPadContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class GetTable_MaroonRp : BaseListRp {

        [DataMember]
        public List<GetTable_MaroonResult> wLst { get; set; }
    }
}