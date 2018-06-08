using RollsMary.IISMonitor.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.IISMonitor.RequestModels {
    [DataContract]
    public class SetOfflineOARt {
        [DataMember]
        public List<GetOfflineOAResult> pLst { get; set; }

        [DataMember]
        public int? pCompNo { get; set; }
    }
}
