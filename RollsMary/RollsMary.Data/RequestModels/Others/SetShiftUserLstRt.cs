using RollsMary.Data.DataContext.OthersContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {
    [DataContract]
    public class SetShiftUserLstRt : BaseRt {
        [DataMember]
        public List<GetShiftUserLstResult> pShiftUserData { get; set; }

        //[DataMember]
        //public int pDateCount { get; set; }
        [DataMember]
        public string pRatio { get; set; }
    }
}
