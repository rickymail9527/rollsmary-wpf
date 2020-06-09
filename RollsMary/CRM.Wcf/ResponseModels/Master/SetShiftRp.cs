using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class SetShiftRp : BaseRp {
        [DataMember]
        public List<SetShiftResult> wLst { get; set; }
    }
}