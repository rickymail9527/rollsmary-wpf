using RollsMary.Data.DataContext.IVRContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.IVR {

    [DataContract]
    public class GetIVRActionVerifyRequestByRowIDRp : BaseListRp {
        [DataMember]
        public GetIVRActionVerifyRequestByRowIDResult wLst { get; set; }
    }
}