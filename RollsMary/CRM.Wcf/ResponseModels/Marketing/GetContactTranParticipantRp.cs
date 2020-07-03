using CRM.Data.DataContext.MarketingDataContext;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetContactTranParticipantRp : BaseRp {
        [DataMember]
        public GetContactTranParticipantResult wLst { get; set; }
    }
}