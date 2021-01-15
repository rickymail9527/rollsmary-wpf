using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class SetCorpEventGuestRp : BaseListRp {
        [DataMember]
        public List<SetCorpEventGuestResult> wLst { get; set; }
    }
}