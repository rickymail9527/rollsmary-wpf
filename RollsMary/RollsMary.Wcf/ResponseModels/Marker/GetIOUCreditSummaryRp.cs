using RollsMary.Data.DataContext.MarkerContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetIOUCreditSummaryRp :BaseListRp{
        [DataMember]
        public List<GetIOUCreditSummaryResult> wLst { get; set; }
    }
}