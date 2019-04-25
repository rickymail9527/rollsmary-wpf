using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.MarkerContext;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetIOUTran_ByCageRp : BaseListRp {
        [DataMember]
        public List<GetIOUTran_ByCageResult> wLst { get; set; }
    }
}