using RollsMary.Data.DataContext.IVRContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.IVR {
    [DataContract]
    public class SetIVRActionVerifyRequestRt : BaseIVRListRt {
        [DataMember]
        public List<GetIVRActionVerifyRequestByRowIDResult> pData { get; set; }
    }
}
