using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class SetParentChildRp : BaseListRp {

        [DataMember]
        public List<SetParentChildResult> wLst { get; set; }
    }
}