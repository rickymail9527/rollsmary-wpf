using RollsMary.IISMonitor.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.IISMonitor.RequestModels {
    [DataContract]
    public class SetOfflineTranBatchRt {
        [DataMember]
        public List<GetOfflineTranBatchResult> pLst { get; set; }

        [DataMember]
        public int pCompNo { get; set; }
    }
}
