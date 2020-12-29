using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class SetCorpEventImportRt : BaseListRt {
        [DataMember]
        public List<GetCorpEventGuestLstResult> pLst { get; set; }
        [DataMember]
        public long? pCorpEventRid { get; set; }

    }
}