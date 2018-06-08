using RollsMary.IISMonitor.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.IISMonitor.RequestModels {
    [DataContract]
    public class SetOfflineTranDtlMappingRt {
        [DataMember]
        public List<GetOfflineTranDtlMappingResult> pLst { get; set; }

        [DataMember]
        public int pCompNo { get; set; }
    }
}
