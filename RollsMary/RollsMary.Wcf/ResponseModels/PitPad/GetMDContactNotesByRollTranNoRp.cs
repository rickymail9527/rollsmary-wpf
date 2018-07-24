using RollsMary.Data.DataContext.PitPadContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {
    [DataContract]
    public class GetMDContactNotesByRollTranNoRp : BaseListRp {
        [DataMember]
        public List<GetMDContactNotesByRollTranNoResult> wLst { get; set; }
    }
}