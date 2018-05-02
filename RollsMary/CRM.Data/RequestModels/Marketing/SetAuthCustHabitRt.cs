using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class SetAuthCustHabitRt : BaseListRt {

        [DataMember]
        public List<SetAuthCustHabitResult> pLst { get; set; }
        

    }
}