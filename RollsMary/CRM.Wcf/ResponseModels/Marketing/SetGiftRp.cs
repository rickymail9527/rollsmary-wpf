using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class SetGiftRp : BaseListRp {

        [DataMember]
        public List<SetGiftResult> wLst { get; set; }
    }
}