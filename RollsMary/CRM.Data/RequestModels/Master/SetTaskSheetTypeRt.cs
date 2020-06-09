using CRM.Data.DataContext.MasterDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetTaskSheetTypeRt : BaseRt {
        [DataMember]
        public List<SetTaskSheetTypeResult> pLst { get; set; }
    }
}
