using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetTaskSheetLst_BaseRp : BaseListRp {
        [DataMember]
        public List<GetTaskSheetLst_Base_MarketingResult> wLst { get; set; }
    }
}