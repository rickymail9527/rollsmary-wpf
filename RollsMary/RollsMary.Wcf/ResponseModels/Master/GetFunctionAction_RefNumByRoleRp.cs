using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.MasterContext;

namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetFunctionAction_RefNumByRoleRp : BaseListRp {
        [DataMember]
        public List<GetFunctionAction_RefNumByRoleResult> wLst { get; set; }
    }
}