using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class SetTaskSheet_ShareRp : BaseRp {
        [DataMember]
        public List<SetTaskSheetResult> wLst { get; set; }
    }
}