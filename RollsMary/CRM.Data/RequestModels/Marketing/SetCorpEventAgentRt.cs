using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class SetCorpEventAgentRt: BaseListRt {
        [DataMember]
        public List<GetCorpEventAgentResult> pLst { get; set; }        

    }
}