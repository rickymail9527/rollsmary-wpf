using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class SetCorpEventRt: BaseListRt {
        [DataMember]
        public List<GetCorpEventResult> pLst { get; set; }        

    }
}