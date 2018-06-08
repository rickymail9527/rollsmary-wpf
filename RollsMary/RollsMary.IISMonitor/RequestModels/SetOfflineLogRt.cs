using RollsMary.IISMonitor.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.IISMonitor.RequestModels {
    [DataContract]
    public class SetOfflineLogRt {
        [DataMember]
        public List<GetOfflineStepLogDtlResult> pLst { get; set; }

        [DataMember]
        public int? pMainCompNo { get; set; }
    }
}
