using RollsMary.Data.DataContext.OthersContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {
    [DataContract]
    public class SetJunketRt : BaseRt {
        [DataMember]
        public List<GetJunket_ByRowIDResult> pJunketData { get; set; }
    }
}
