using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class SetCustomQueryFilter_ShareRp : BaseListRp {
        [DataMember]
        public List<SetCustomQueryFilterResult> wLst { get; set; }
    }
}