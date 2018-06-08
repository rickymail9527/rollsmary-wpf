using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {
    [DataContract]
    public class SetOfflineOARt : BaseListRt {
        [DataMember]
        public List<GetOfflineOAResult> pLst { get; set; }
    }
}
