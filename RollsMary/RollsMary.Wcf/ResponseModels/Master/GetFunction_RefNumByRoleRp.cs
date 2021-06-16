using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.MasterContext;

namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetFunction_RefNumByRoleRp : BaseListRp {
        [DataMember]
        public List<GetFunction_RefNumByRoleResult> wLst { get; set; }
    }
}