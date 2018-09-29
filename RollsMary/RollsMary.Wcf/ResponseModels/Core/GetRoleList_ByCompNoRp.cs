using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Core {
    [DataContract]
    public class GetRoleList_ByCompNoRp : BaseListRp {
        [DataMember]
        public List<GetRoleList_ByCompNoResult> wLst { get; set; }
    }
}