using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class SetParentChildRt : BaseListRt {

        [DataMember]
        public List<SetParentChildResult> pLst { get; set; }
        

    }
}