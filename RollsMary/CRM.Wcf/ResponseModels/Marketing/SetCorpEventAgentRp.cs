using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class SetCorpEventAgentRp : BaseListRp {
        [DataMember]
        public List<SetCorpEventAgentResult> wLst { get; set; }
    }
}