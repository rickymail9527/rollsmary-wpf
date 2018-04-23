using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class SetCounterDtlRt: BaseListRt {

        [DataMember]
        public List<SetCounterDtlResult> pLst { get; set; }
        

    }
}