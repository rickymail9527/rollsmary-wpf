using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class GetKPIReturnMCommSetRp : BaseListRp {

        [DataMember]
        public List<GetKPIReturnMCommSetResult> wLst { get; set; }
    }
}