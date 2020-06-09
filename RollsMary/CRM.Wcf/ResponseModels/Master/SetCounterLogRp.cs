using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class SetCounterLogRp : BaseRp {
        [DataMember]
        public List<SetCounterLogResult> wLst { get; set; }
    }
}