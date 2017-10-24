using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class GetCorpEventAgentLstRp : BaseListRp {

        [DataMember]
        public List<GetCorpEventAgentLstResult> wLst { get; set; }
    }
}