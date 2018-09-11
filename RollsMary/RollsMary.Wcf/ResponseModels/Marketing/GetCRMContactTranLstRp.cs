using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetCRMContactTranLstRp : BaseListRp {
        [DataMember]
        public List<GetCRMContactTranLstResult> wLst { get; set; }
    }
}