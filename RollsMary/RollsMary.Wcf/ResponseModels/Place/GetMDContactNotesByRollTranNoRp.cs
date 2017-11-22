using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetMDContactNotesByRollTranNoRp : BaseListRp {
        [DataMember]
        public List<GetMDContactNotesByRollTranNoResult> wLst { get; set; }
    }
}