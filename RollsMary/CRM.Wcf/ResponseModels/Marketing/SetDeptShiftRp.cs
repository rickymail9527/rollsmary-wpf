using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class SetDeptShiftRp : BaseListRp {

        [DataMember]
        public List<SetDeptShiftResult> wLst { get; set; }
    }
}