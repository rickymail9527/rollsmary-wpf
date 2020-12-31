using CRM.Data.DataContext.MarketingDataContext;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetContactTranRp : BaseRp {
        [DataMember]
        public GetContactTranResult wLst { get; set; }
    }
}