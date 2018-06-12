using RollsMary.IISMonitorModel.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.IISMonitorModel.RequestModels {
    [DataContract]
    public class SetOfflineTranDtlMappingRt {
        [DataMember]
        public List<GetOfflineTranDtlMappingResult> pLst { get; set; }

        [DataMember]
        public int pCompNo { get; set; }
    }
}
