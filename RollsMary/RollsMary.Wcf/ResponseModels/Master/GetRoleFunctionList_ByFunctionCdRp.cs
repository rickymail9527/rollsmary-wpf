using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetRoleFunctionList_ByFunctionCdRp : BaseListRp {
        [DataMember]
        public List<GetRoleFunctionList_ByFunctionCdResult> wLst { get; set; }
    }
}