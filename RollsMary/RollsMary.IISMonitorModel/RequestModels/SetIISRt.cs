using RollsMary.IISMonitorModel.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.IISMonitorModel.RequestModels {
    [DataContract]
    public class SetIISRt {
        [DataMember]
        public List<GetIISResult> pLst { get; set; }
    }
}
