using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetRoleFunctionList_ByRoleCdRp : BaseListRp {

        [DataMember]
        public List<GetRoleFunctionList_ByRoleCdResult> wLst { get; set; }
    }
}