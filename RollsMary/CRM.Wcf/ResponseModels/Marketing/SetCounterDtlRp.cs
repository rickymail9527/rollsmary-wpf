using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class SetCounterDtlRp : BaseListRp {

        [DataMember]
        public List<SetCounterDtlResult> wLst { get; set; }
    }
}