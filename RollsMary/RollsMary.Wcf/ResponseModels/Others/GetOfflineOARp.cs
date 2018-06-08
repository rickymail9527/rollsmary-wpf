using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class GetOfflineOARp : BaseRp {
        [DataMember]
        public List<GetOfflineOAResult> wLst { get; set; }
    }
}