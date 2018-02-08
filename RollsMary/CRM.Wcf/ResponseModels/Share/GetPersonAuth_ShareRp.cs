using CRM.Data.DataContext.ShareContext;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetPersonAuth_ShareRp : BaseListRp {
        [DataMember]
        public List<GetPersonAuthResult> wLst { get; set; }
    }
}