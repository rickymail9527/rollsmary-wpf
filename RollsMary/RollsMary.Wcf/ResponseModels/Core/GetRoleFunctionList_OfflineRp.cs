using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Core {
    [DataContract]
    public class GetRoleFunctionList_OfflineRp : BaseListRp {
        [DataMember]
        public List<GetRoleFunctionList_OfflineResult> wLst { get; set; }
    }
}