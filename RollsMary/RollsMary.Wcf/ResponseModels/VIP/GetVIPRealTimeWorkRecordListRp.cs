

using RollsMary.Data.DataContext.VIPContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    public class GetVIPRealTimeWorkRecordListRp : BaseListRp {
        [DataMember]
        public List<GetVIPRealTimeWorkRecordListResult> wLst { get; set; }

    }
}