using RollsMary.Data.DataContext.MarkerContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetIOUTranSource_ByGuidRp : BaseListRp{
        [DataMember]
        public List<GetIOUTranSource_ByGuidResult> wLst { get; set; }
    }
}