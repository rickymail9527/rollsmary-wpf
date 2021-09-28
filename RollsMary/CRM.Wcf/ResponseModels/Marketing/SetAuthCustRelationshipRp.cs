using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class SetAuthCustRelationshipRp : BaseListRp {

        [DataMember]
        public List<SetAuthCustRelationshipResult> wLst { get; set; }
    }
}