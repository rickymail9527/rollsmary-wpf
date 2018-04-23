using RollsMary.Data.DataContext.MarkerContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetCapitalTranFreezeDtl_Amount_ByRefNoIOUTypeRp:BaseListRp {
        [DataMember]
        public List<GetCapitalTranFreezeDtl_Amount_ByRefNoIOUTypeResult> wLst { get; set; }
    }
}