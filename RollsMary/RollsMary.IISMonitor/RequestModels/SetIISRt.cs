using RollsMary.IISMonitor.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.IISMonitor.RequestModels {
    [DataContract]
    public class SetIISRt {
        [DataMember]
        public List<GetIISResult> pLst { get; set; }
    }
}
