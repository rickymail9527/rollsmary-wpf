using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {
    [DataContract]
    public class GetDeviceListRp : BaseListRp {

        [DataMember]
        public List<GetDeviceListResult> wLst { get; set; }
    }
}