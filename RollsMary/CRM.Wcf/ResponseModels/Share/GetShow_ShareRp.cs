using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetShow_ShareRp :BaseListRp
    {
        [DataMember]
        public List<GetShowResult> wLst { get; set; }
    }
}