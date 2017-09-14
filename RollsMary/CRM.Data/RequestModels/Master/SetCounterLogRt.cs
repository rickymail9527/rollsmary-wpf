using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetCounterLogRt : BaseListRt {

        [DataMember]
        public List<SetCounterLogResult> pLst { get; set; }
    }
}
