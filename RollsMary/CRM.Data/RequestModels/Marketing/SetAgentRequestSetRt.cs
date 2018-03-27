using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class SetAgentRequestSetRt : BaseListRt {

        [DataMember]
        public List<SetAgentRequestSetResult> pLst { get; set; }


    }
}