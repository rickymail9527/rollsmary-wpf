using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetContactTranLstRp : BaseListRp {
        [DataMember]
        public List<GetContactTranLstResult> wLst { get; set; }
    }
}