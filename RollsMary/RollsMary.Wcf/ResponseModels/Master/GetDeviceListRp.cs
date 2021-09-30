using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetDeviceListRp : BaseListRp {

        [DataMember]
        public List<GetDeviceListResult> wLst { get; set; }
    }
}