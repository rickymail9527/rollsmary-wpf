using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class GetOfflineOALstRp : BaseListRp {
        [DataMember]
        public List<GetOfflineOALstResult> wLst { get; set; }
    }
}