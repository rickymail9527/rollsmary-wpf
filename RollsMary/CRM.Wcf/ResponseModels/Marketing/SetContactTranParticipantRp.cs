using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class SetContactTranParticipantRp : BaseRp {
        [DataMember]
        public List<SetContactTranParticipantResult> wLst { get; set; }
    }
}