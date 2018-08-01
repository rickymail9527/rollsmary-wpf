using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class SetCustomQuery_ShareRp : BaseListRp {
        [DataMember]
        public List<SetCustomQueryResult> wLst { get; set; }
    }
}