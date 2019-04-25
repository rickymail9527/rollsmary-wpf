using RollsMary.Data.DataContext.MarkerContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetSpecialIOUPenalty_DtlRp : BaseListRp{
        [DataMember]
        public List<GetSpecialIOUPenalty_DtlResult> wLst { get; set; }
    }
}