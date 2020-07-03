using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.SUNERP.MarkerContext;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetCreditApplicationListRp : BaseListRp {
        [DataMember]
        public List<GetCreditApplicationListResult> wLst { get; set; }
    }
}