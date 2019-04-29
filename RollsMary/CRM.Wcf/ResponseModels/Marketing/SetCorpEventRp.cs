using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class SetCorpEventRp : BaseListRp {
        [DataMember]
        public List<SetCorpEventResult> wLst { get; set; }
    }
}