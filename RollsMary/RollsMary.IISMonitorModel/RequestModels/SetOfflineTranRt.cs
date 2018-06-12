using RollsMary.IISMonitorModel.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.IISMonitorModel.RequestModels {
    [DataContract]
    public class SetOfflineTranRt {
        [DataMember]
        public List<GetOfflineTranResult> pLst { get; set; }

        [DataMember]
        public int pCompNo { get; set; }
    }
}
