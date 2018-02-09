using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class GetCorpEventRp : BaseListRp {

        [DataMember]
        public List<GetCorpEventResult> wLst { get; set; }
    }
}