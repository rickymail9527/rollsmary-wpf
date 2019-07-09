using RollsMary.Data.DataContext.MarkerContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetBPlayTranDtl_MarkerRp : BaseListRp {

        [DataMember]
        public List<GetBPlayTranDtl_MarkerResult> wLst { get; set; }
    }
}