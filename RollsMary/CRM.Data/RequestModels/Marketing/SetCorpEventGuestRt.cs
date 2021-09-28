using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class SetCorpEventGuestRt: BaseListRt {
        [DataMember]
        public List<GetCorpEventGuestResult> pLst { get; set; }        

    }
}