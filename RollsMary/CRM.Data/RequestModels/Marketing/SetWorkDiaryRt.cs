using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class SetWorkDiaryRt: BaseListRt {

        [DataMember]
        public List<SetWorkDiaryResult> pLst { get; set; }
        

    }
}