using CRM.Data.DataContext.ShareContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class SetUnqualified_ShareRt : BaseRt {
        [DataMember]
        public List<GetUnqualified_ShareResult> pLst { get; set; }
    }
}
