using CRM.Data.DataContext.MasterDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetSpaRt : BaseRt {
        [DataMember]
        public List<SetSpaResult> pLst { get; set; }
    }
}