using RollsMary.Data.DataContext.MarkerContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetRptIOUPenalty_DtlRp: BaseListRp{
        [DataMember]
        public List<GetRptIOUPenalty_DtlResult> wLst { get; set; }
    }
}