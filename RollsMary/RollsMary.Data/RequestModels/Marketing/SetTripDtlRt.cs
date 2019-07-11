using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class SetTripDtlRt : BaseListRt {
        [DataMember]
        public List<GetTripDtlResult> pTripDtlList { get; set; }
    }
}
