using RollsMary.Data.DataContext.MarkerContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetIOUCreditSummaryV2Rp :BaseListRp{
        [DataMember]
        public List<GetIOUCreditSummaryV2Result> wLst { get; set; }
    }
}