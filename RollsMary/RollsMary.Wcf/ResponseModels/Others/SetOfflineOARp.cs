using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class SetOfflineOARp : BaseListRp {
        [DataMember]
        public List<SetOfflineOAResult> wLst { get; set; }
    }
}