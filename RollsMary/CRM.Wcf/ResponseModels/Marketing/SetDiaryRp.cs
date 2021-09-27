using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class SetDiaryRp : BaseListRp {
        [DataMember]
        public List<SetDiaryResult> wLst { get; set; }
    }
}