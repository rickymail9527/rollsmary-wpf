using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetRoleList_ByCompNoRp:BaseListRp {
        [DataMember]
        public List<GetRoleList_ByCompNoResult> wLst { get; set; }
    }
}