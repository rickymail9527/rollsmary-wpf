using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class GetSpecifyDinnerRp : BaseListRp {

        [DataMember]
        public List<GetSpecifyDinnerResult> wLst { get; set; }
    }
}