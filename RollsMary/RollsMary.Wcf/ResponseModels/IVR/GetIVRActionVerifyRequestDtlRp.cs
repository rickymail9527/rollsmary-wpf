using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.IVRContext;

namespace RollsMary.Wcf.ResponseModels.IVR {

    [DataContract]
    public class GetIVRActionVerifyRequestDtlRp : BaseListRp {
        [DataMember]
        public List<GetIVRActionVerifyRequestDtlResult> wLst { get; set; }
    }
}