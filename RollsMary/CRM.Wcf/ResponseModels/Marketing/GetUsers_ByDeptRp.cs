using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class GetUsers_ByDeptRp : BaseListRp {

        [DataMember]
        public List<GetUsers_ByDeptResult> wLst { get; set; }
    }
}