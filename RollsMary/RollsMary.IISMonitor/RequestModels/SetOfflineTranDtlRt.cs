using RollsMary.IISMonitor.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.IISMonitor.RequestModels {
    [DataContract]
    public class SetOfflineTranDtlRt {
        [DataMember]
        public List<GetOfflineTranDtlResult> pLst { get; set; }

        [DataMember]
        public int pCompNo { get; set; }
    }
}
