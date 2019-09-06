using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class GetCorpEventAgentRp : BaseListRp {

        [DataMember]
        public List<GetCorpEventAgentResult> wLst { get; set; }
    }
}