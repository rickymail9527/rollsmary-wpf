using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class SetIVRSuccessRp : BaseListRp {
        [DataMember]
        public List<SetIVRSuccessResult> wLst { get; set; }
    }
}