using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class SetUnqualified_ShareRp : BaseRp {
        [DataMember]
        public List<SetUnqualifiedResult> wLst { get; set; }
    }
}