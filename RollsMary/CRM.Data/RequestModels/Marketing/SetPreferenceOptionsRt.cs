using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class SetPreferenceOptionsRt : BaseListRt {
        [DataMember]
        public List<GetPreferenceOptionsResult> pLst { get; set; }
    }
}
