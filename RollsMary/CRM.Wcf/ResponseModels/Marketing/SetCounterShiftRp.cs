using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class SetCounterShiftRp : BaseListRp {

        [DataMember]
        public List<SetCounterShiftResult> wLst { get; set; }
    }
}