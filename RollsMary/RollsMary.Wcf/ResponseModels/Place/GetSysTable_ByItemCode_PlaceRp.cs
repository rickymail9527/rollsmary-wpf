using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetSysTable_ByItemCode_PlaceRp : BaseListRp{
        [DataMember]
        public List<GetSysTable_ByItemCode_PlaceResult> wLst { get; set; }
    }
}