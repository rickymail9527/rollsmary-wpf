using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {

    [DataContract]
    public class GetDeviceIdentityMappingRp : BaseRp {

        [DataMember]
        public List<GetDeviceIdentityMappingResult> wLst { get; set; }
    }
}