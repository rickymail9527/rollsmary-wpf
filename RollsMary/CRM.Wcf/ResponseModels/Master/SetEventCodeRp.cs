using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class SetEventCodeRp : BaseRp {
        [DataMember]
        public List<SetEventCodeResult> wLst { get; set; }
    }
}