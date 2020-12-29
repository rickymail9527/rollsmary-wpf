using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetMDBossPhoto_ByAgentCodeInRp : BaseListRp {
        [DataMember]
        public List<GetMDBossPhoto_ByAgentCodeInResult> wLst { get; set; }
    }
}