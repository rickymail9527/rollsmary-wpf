using RollsMary.Data.DataContext.MasterContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class SetInterestRateRt : BaseRt {

        [DataMember]
        public List<GetInterestRate_ByRowIDResult> pInterestRateData { get; set; }
    }
}