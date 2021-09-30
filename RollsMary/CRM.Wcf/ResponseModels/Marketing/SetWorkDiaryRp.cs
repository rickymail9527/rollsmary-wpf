using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class SetWorkDiaryRp : BaseListRp {

        [DataMember]
        public List<SetWorkDiaryResult> wLst { get; set; }
    }
}