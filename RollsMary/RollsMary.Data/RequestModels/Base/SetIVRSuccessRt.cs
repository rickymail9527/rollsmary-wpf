using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class SetIVRSuccessRt : BaseListRt {
        [DataMember]
        public List<GetIVRSuccessResult> pLst { get; set; }
    }
}
