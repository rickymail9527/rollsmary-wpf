using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetAdviceRefNoLstRp : BaseListRp {
        [DataMember]
        public List<GetAdviceRefNoLstResult> wLst { get; set; }
    }
}