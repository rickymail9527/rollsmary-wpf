using CRM.Data.DataContext.MasterDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetShiftHandoverRt : BaseRt {
        [DataMember]
        public List<SetShiftHandoverResult> pLst { get; set; }
    }
}