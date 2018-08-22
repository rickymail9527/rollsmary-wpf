using RollsMary.Data.DataContext.PitPadContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {
    [DataContract]
    public class GetMDContactNotesDtlLstRp : BaseListRp {
        [DataMember]
        public List<GetMDContactNotesDtlLstResult> wLst { get; set; }


    }
}