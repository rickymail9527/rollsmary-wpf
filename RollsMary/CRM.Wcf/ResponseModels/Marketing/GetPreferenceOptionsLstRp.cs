using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetPreferenceOptionsLstRp : BaseListRp {
        [DataMember]
        public List<GetPreferenceOptionsLstResult> wLst { get; set; }
    }
}