using RollsMary.Data.DataContext.MasterContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class SetShiftUserRt : BaseRt {

        [DataMember]
        public List<GetShiftUserLstResult> pShiftUserData { get; set; }

        [DataMember]
        public int pDateCount { get; set; }
        [DataMember]
        public string pRatio { get; set; }
    }
}