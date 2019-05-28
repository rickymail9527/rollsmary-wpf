using RollsMary.Data.DataContext.PlaceContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class SetProcessMDContactNotesRt : BaseRt {

        [DataMember]
        public List<GetMDContactNotesLstResult> pLst { get; set; }

        [DataMember]
        public List<GetMDContactNotesDtlLstResult> pDltLst { get; set; }

        [DataMember]
        public char? pIsEditbyMDFollow { get; set; }
    }
}
