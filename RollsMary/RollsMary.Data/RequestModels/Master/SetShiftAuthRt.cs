using RollsMary.Data.DataContext.MasterContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class SetShiftAuthRt : BaseRt {

        [DataMember]
        public List<GetShiftAuthListResult> pShiftAuthData { get; set; }

        [DataMember]
        public int pDateCount { get; set; }
    }
}