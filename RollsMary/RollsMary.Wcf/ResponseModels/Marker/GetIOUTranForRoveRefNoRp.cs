using RollsMary.Data.DataContext.MarkerContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetIOUTranForRoveRefNoRp : BaseListRp {
        [DataMember]
        public List<GetIOUTranForRoveRefNoResult> wLst { get; set; }
    }
}