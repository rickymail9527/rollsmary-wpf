using RollsMary.Data.DataContext.CreditControlContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class SetCreditControlBookmarkRt : BaseRt {

        [DataMember]
        public List<GetCreditControlBookmarkResult> pGetCreditControlBookmarkResult { get; set; }
    }
}