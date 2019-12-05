using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {
    public class SetContactTranRp : BaseRp {
        [DataMember]
        public List<SetContactTranResult> wLst { get; set; }
    }
}