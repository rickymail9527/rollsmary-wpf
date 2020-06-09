using CRM.Data.DataContext.ShareContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class SetCustomQuery_ShareRt : BaseRt {
        [DataMember]
        public List<GetMUsr_ById_ShareResult> pLst { get; set; }
    }
}
