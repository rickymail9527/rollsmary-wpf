using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetMDContactNotesByRefRIDRp : BaseListRp {
        [DataMember]
        public List<GetMDContactNotesByRefRIDResult> wLst { get; set; }
    }
}
