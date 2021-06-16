using RollsMary.Data.DataContext.PlaceContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class GetTableSummaryRp : BaseListRp {

        [DataMember]
        public List<GetTableSummaryResult> wLst { get; set; }
    }
}