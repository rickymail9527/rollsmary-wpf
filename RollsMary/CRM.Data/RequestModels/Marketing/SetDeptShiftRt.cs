using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class SetDeptShiftRt : BaseListRt {

        [DataMember]
        public List<SetDeptShiftResult> pLst { get; set; }

    }
}
