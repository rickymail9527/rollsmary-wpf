using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetRoleLstRp : BaseListRp {

        [DataMember]
        public List<GetRoleListResult> wLst { get; set; }
    }
}