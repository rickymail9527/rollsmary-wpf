using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetOperateLocationGrpLstRp : BaseListRp {

        [DataMember]
        public List<GetOperateLocationGrpLstResult> wLst { get; set; }
    }
}