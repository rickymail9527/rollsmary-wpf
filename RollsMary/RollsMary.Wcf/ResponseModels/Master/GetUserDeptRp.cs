using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetUserDeptRp : BaseListRp {
        [DataMember]
        public List<GetUserDeptResult> wLst { get; set; }
    }
}