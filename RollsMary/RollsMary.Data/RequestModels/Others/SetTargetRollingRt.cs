using RollsMary.Data.DataContext.OthersContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {
    [DataContract]
    public class SetTargetRollingRt : BaseRt {
        [DataMember]
        //public List<SetTargetRollingResult> pLst { get; set; }
        public List<GetTargetRollingResult> pGetTargetRolling_Lst { get; set; }
    }
}
