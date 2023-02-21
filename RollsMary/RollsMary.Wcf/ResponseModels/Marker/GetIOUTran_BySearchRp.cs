using RollsMary.Data.DataContext.MarkerContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetIOUTran_BySearchRp : BaseListRp {
        [DataMember]
        public List<GetIOUTran_BySearchResult> wLst { get; set; }
    }
}