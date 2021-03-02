using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetTableSummary_ByCompNoRp : BaseListRp{
        [DataMember]
        public List<GetTableSummary_ByCompNoResult> wLst { get; set; }
    }
}