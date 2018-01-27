using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class SetPreferenceOptionsRp : BaseListRp {
        [DataMember]
        public List<SetPreferenceOptionsResult> wLst { get; set; }
    }
}