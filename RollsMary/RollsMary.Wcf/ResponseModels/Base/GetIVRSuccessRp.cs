using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetIVRSuccessRp : BaseListRp {
        [DataMember]
        public List<GetIVRSuccessResult> wLst { get; set; }
    }
}