using RollsMary.Data.DataContext.PitPadContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class GetCompTableRp : BaseListRp {

        [DataMember]
        public List<GetCompTableResult> wLst { get; set; }
    }
}