using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class SetAuthCustRelationshipRt : BaseListRt {

        [DataMember]
        public List<SetAuthCustRelationshipResult> pLst { get; set; }
        

    }
}