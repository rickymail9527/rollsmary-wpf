using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetServiceCounterLogRt : BaseListRt {
        [DataMember]
        public List<SetServiceCounterLogResult> pLst { get; set; }
    }
}
