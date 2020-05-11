using CRM.Data.DataContext.MasterDataContext;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class SetCounterLogRp : BaseListRp {
        [DataMember]
        public List<SetCounterLogResult> wLst { get; set; }
    }
}