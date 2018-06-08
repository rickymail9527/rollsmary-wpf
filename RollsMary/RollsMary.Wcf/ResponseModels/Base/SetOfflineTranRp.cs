using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class SetOfflineTranRp : BaseListRp {
        [DataMember]
        public List<SetOfflineTranResult> wLst { get; set; }
    }
}