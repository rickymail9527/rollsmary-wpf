using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class SetServerCounterLogRp : BaseListRp {
        [DataMember]
        public List<SetServiceCounterLogResult> wLst { get; set; }

    }
}