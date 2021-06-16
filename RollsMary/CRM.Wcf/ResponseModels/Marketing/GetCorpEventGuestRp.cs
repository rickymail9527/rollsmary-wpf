using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class GetCorpEventGuestRp : BaseListRp {

        [DataMember]
        public List<GetCorpEventGuestResult> wLst { get; set; }
    }
}