using RollsMary.Data.DataContext.MarkerContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetCapitalTranRp : BaseListRp {
        [DataMember]
        public List<GetCapitalTranResult> wLst { get; set; }
    }
}