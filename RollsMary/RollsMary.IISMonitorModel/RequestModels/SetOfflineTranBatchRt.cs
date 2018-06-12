using RollsMary.IISMonitorModel.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.IISMonitorModel.RequestModels {
    [DataContract]
    public class SetOfflineTranBatchRt {
        [DataMember]
        public List<GetOfflineTranBatchResult> pLst { get; set; }

        [DataMember]
        public int pCompNo { get; set; }
    }
}
