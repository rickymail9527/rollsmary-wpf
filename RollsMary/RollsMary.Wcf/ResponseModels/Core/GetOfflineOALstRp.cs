using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {
    [DataContract]
    public class GetOfflineOALstRp : BaseListRp {
        [DataMember]
        public List<GetOfflineOALstResult> wLst { get; set; }
    }
}