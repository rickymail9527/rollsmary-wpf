using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class SetCustomQueryColumn_ShareRp : BaseListRp {
        [DataMember]
        public List<SetCustomQueryColumnResult> wLst { get; set; }
    }
}