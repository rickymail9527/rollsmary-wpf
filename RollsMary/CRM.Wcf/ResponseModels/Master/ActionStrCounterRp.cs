using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class ActionStrCounterRp : BaseRp {
        [DataMember]
        public List<ActionServiceCounterResult> wLst { get; set; }

        [DataMember]
        public long wServiceCounterRowID { get; set; }
    }
}