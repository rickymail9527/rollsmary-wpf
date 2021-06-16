using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class GetCorpEventLstRp : BaseListRp {

        [DataMember]
        public List<GetCorpEventLstResult> wLst { get; set; }
    }
}