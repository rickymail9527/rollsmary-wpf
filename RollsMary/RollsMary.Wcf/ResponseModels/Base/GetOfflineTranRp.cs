using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetOfflineTranRp : BaseListRp {
        [DataMember]
        public List<GetOfflineTranResult> wLst { get; set; }
    }
}