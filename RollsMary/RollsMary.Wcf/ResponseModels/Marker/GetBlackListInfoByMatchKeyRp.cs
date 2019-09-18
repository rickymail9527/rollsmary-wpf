using RollsMary.Data.DataContext.SUNERP.MarkerContext;
using System.Collections.Generic;
using System.Runtime.Serialization;
namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetBlackListInfoByMatchKeyRp : BaseListRp {
        [DataMember]
        public List<GetBlackListInfoByMatchKeyResult> wLst { get; set; }
    }
}