using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class SetGiftRt : BaseListRt {

        [DataMember]
        public List<GetGiftResult> pLst { get; set; }

    }
}