using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetContactTranParticipantLstRp : BaseListRp {
        [DataMember]
        public List<GetContactTranParticipantLstResult> wLst { get; set; }
    }
}