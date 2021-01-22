using RollsMary.Data.DataContext.CoreContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {

    [DataContract]
    public class SetDeviceIdentityMappingRt : BaseRt {

        [DataMember]
        public List<GetDeviceIdentityMappingResult> pDataList { get; set; }
    }
}