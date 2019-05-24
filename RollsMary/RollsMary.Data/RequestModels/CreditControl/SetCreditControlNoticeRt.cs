using RollsMary.Data.DataContext.CreditControlContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class SetCreditControlNoticeRt : BaseRt {

        [DataMember]
        public List<GetCreditControlNotice_ByRowIDResult> pLst { get; set; }
    }
}