using RollsMary.Data.DataContext.IVRContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.IVR {
    [DataContract]
    public class SetIVRActionVerifyRequestRt : BaseListRt {
        [DataMember]
        public List<GetIVRActionVerifyRequestByRowIDResult> pData { get; set; }
    }
}
