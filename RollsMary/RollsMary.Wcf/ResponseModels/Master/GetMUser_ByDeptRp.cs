using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    public class GetMUser_ByDeptRp : BaseListRp {

        [DataMember]
        public List<GetMUser_ByDeptResult> wLst { get; set; }
    }
}