using System.Collections.Generic;
using RollsMary.Data.DataContext.PlaceContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class GetRoleFunctionList_ByTypeRp : BaseListRp {

        [DataMember]
        public List<GetRoleFunctionList_ByTypeResult> wLst { get; set; }
    }
}