using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetAgentLstByAngentCodeLstRp : BaseListRp {
        [DataMember]
        public List<GetAgentLstByAngentCodeLstResult> wLst { get; set; }
    }
}