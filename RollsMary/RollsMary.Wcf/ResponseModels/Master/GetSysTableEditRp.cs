using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetSysTableEditRp : BaseListRp {
        [DataMember]
        public List<GetSysTable_ByItemCode_EditResult> wLst { get; set; }
    }
}