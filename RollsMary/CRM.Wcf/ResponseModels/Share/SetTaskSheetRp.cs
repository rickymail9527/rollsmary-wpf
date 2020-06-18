using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class SetTaskSheetRp : BaseRp {
        [DataMember]
        public List<SetTaskSheetResult> wLst { get; set; }
    }
}