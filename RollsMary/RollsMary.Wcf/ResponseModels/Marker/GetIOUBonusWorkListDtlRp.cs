using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.MarkerContext;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetIOUBonusWorkListDtlRp : BaseListRp {
        [DataMember]
        public List<GetIOUBonusWorkListDtlResult> wLst { get; set; }
    }
}