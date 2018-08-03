using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class GetCorpEventGuestLstRp : BaseListRp {

        [DataMember]
        public List<GetCorpEventGuestLstResult> wLst { get; set; }
    }
}