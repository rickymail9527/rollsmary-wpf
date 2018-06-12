using RollsMary.IISMonitorModel.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.IISMonitorModel.RequestModels {
    [DataContract]
    public class SetOfflineTranDtlRt {
        [DataMember]
        public List<GetOfflineTranDtlResult> pLst { get; set; }

        [DataMember]
        public int pCompNo { get; set; }
    }
}
