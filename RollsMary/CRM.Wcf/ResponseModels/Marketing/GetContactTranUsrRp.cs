using CRM.Data.DataContext.MarketingDataContext;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetContactTranUsrRp : BaseRp {
        [DataMember]
        public GetContactTranUsrResult wLst { get; set; }
    }
}