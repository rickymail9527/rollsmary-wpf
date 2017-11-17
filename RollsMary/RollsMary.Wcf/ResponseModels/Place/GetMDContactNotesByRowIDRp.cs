using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetMDContactNotesByRowIDRp : BaseListRp {
        [DataMember]
        public List<GetMDContactNotesByRowIDResult> wLst { get; set; }
    }
}