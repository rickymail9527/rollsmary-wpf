using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetMDContactNotesDtlLstRp : BaseListRp {
        [DataMember]
        public List<GetMDContactNotesDtlLstResult> wLst { get; set; }


    }
}