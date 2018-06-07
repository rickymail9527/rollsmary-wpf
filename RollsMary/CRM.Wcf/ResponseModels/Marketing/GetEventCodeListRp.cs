using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetEventCodeListRp : BaseListRp {
        [DataMember]
        public List<GetEventCodeListResult> wLst { get; set; }
    }
}