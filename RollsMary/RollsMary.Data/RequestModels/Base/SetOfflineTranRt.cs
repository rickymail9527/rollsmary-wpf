using RollsMary.Data.DataContext.BaseContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class SetOfflineTranRt : BaseRt {
        [DataMember]
        public List<GetOfflineTranResult> pLst { get; set; }
    }
}
