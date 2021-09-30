using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class GetEvent_ByExpireDtRp : BaseListRp {
        [DataMember]
        public List<GetEvent_ByExpireDtResult> wLst { get; set; }
    }
}