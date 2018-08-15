using System.Collections.Generic;
using RollsMary.Data.DataContext.PitPadContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class GetRoleFunctionList_ByTypeRp : BaseListRp {

        [DataMember]
        public List<GetRoleFunctionList_ByTypeResult> wLst { get; set; }
    }
}