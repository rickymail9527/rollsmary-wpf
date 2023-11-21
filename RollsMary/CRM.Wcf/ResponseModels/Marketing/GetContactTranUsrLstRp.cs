using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;
namespace CRM.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetContactTranUsrLstRp : BaseListRp {
        [DataMember]
        public List<GetContactTranUsrLstResult> wLst { get; set; }
    }
}