using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetSysTableLstRp : BaseListRp {
        [DataMember]
        public List<GetSysTableLstResult> wLst { get; set; }
    }
}