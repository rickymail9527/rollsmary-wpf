using RollsMary.Data.DataContext.MarkerContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetIVRActionVerifyRequestDtlByRidRp : BaseListRp {
        [DataMember]
        public List<GetIVRActionVerifyRequestDtlByRidResult> wLst { get; set; }
    }
}