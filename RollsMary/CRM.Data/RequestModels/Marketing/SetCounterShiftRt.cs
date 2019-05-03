using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class SetCounterShiftRt : BaseListRt {

        [DataMember]
        public List<SetCounterShiftResult> pLst { get; set; }

    }
}
