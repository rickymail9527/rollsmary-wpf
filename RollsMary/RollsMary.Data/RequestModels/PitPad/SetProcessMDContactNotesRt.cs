using RollsMary.Data.DataContext.PitPadContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {
    [DataContract]
    public class SetProcessMDContactNotesRt : BaseRt {

        [DataMember]
        public List<GetMDContactNotesLstResult> pLst { get; set; }

        [DataMember]
        public List<GetMDContactNotesDtlLstResult> pDltLst { get; set; }
    }
}
