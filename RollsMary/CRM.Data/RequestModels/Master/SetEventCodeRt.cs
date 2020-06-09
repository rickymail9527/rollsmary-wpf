using CRM.Data.DataContext.MasterDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetEventCodeRt : BaseRt {
        [DataMember]
        public List<SetEventCodeResult> pLst { get; set; }
    }
}