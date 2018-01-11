using RollsMary.Data.DataContext.MarkerContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetTelebetTranDtlRp : BaseListRp {
        [DataMember]
        public List<GetTelebetTranDtlResult> wLst { get; set; }
    }
}