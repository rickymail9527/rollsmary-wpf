using RollsMary.Data.DataContext.CreditControlContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class SetCreditControlContactRt : BaseRt {

        [DataMember]
        public List<GetCreditControlContact_ByRowIDResult> pCreditControlContact { get; set; }

        [DataMember]
        public List<GetCreditControlContactDtlResult> pCreditControlContactDtl { get; set; }
    }
}