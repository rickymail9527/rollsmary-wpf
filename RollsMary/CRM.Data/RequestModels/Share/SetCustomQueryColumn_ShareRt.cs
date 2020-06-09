using CRM.Data.DataContext.ShareContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class SetCustomQueryColumn_ShareRt : BaseRt {
        [DataMember]
        public List<GetCustomQueryColumnResult> pLst { get; set; }
    }
}
